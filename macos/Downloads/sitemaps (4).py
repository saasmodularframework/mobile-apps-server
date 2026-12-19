from django.contrib.sitemaps import Sitemap
from django.urls import reverse, get_resolver
from datetime import datetime
# Import your model (assuming your models.py is in 'myapp' or similar)
from django.db.models import Count # <--- NEW IMPORT for counting favorites
from .models import Ad, Category, Fav, UserCategoryPreference, Popularity, Availability, HighlightStage, Seasonality, PriceRange, ApplicationCondition, TextPreference, Functionality, TargetAudience, OperatingSystem, ComputerComponent, DeviceCompatibility, ApplicationPerformanceManagement, SpecialFeature, RuntimeStability, NavigationalQuality, NetworkMetric, ScalabilityOption, ApplicationLanguage, LanguageDependency  # ONLY AD is needed for dynamic content sitemaps
from django.conf import settings

# --------------------------
# 1. Sitemap for Dynamic Model (Ad/Product Details)
# --------------------------
class AdSitemap(Sitemap):
    # Dynamic content will likely change often
    changefreq = "daily"
    # Priority for product/detail pages is usually high
    priority = 0.8

    def items(self):
        # Only include ads that are currently available for sale.
        # This uses the 'is_available' BooleanField from your Ad model.
        # It's good practice to also ensure it's not archived, if applicable:
        # .exclude(status='archived')
        return Ad.objects.filter(is_available=True).order_by('-updated_at')

    def lastmod(self, obj):
        # Use the ad's last update time from your Ad model
        return obj.updated_at

    def location(self, obj):
        # Generates the absolute URL using the 'ad_detail' URL pattern
        # which takes the 'slug' as an argument.
        return reverse('ads:ad_detail', kwargs={'slug': obj.slug})

# --------------------------
# 2. NEW Sitemap for FIVE MOST FAVORITED Ads
# --------------------------
class TopAdsSitemap(Sitemap):
    # These are highly popular and should be indexed quickly
    changefreq = "daily"
    priority = 0.9 # High priority

    def items(self):
        # 1. Annotate each Ad with the count of related Fav objects
        # 2. Filter out Ads with zero favorites
        # 3. Order by the favorite count (descending)
        # 4. Limit to the top 5
        return Ad.objects.filter(is_available=True)\
                   .annotate(fav_count=Count('fav'))\
                   .filter(fav_count__gt=0)\
                   .order_by('-fav_count')[:20]

    def lastmod(self, obj):
        # Use the ad's last update time
        return obj.updated_at

    def location(self, obj):
        # Links to the Ad Detail page
        return reverse('ads:ad_detail', kwargs={'slug': obj.slug})

# --------------------------
# 3. NEW Sitemap for Popularity Pages (Bestsellers / New Arrivals)
# --------------------------
class PopularitySitemap(Sitemap):
    # These landing pages are important and change based on product flux
    changefreq = "daily"
    priority = 0.7

    def items(self):
        # Return all objects from your new Popularity model
        return Popularity.objects.all().order_by('name')

    def lastmod(self, obj):
        # Use the popularity object's last update time
        return obj.updated_at

    def location(self, obj):
        # Generates the absolute URL using the 'popularity_detail' URL pattern
        return reverse('ads:popularity_detail', kwargs={'slug': obj.slug})


class AvailabilitySitemap(Sitemap):
    # Set changefreq and priority for category listing pages
    changefreq = "weekly"
    priority = 0.6

    def items(self):
        # Return all objects from the Availability model
        return Availability.objects.all()

    def lastmod(self, obj):
        # Assuming you want the last modification date of the newest ad in this category
        # This requires traversing the relationship
        latest_ad = obj.ads.order_by('-updated_at').first()
        if latest_ad:
            return latest_ad.updated_at
        return None

    def location(self, obj):
        # Use the name of the URL pattern you defined for this view
        # The slug is used to build the URL
        return reverse('ads:availability_detail', kwargs={'slug': obj.slug}) # NOTE: Assuming your Availability model has a 'slug' field, or you should use 'status_name'

class HighlightStageSitemap(Sitemap):
    # Highlight stage pages are generally important for filtering,
    # but might not change as often as popularity rankings.
    changefreq = "weekly"
    priority = 0.6

    def items(self):
        # Returns a QuerySet of all HighlightStage objects.
        # Adding .order_by() is good practice for consistent ordering.
        return HighlightStage.objects.all().order_by('stage_name')

    def lastmod(self, obj):
        # Uses the 'updated_at' field from the HighlightStage model itself.
        return obj.updated_at

    def location(self, obj):
        # Generates the absolute URL using the slug.
        # NOTE: You must have a URL pattern named 'ads:highlight_stage_detail'
        # defined in your URL configuration for this to work.
        try:
            return reverse('ads:highlight_stage_detail', kwargs={'slug': obj.slug})
        except Exception:
            # Handle case where the URL pattern is missing or slug is None
            return None

class SeasonalitySitemap(Sitemap):
    """
    Sitemap generator for all Seasonality (Seasonal/Theme Collection) detail pages.
    """
    # Seasonal/Collection pages change when new items are added, so "weekly" is reasonable.
    changefreq = "weekly"

    # Priority is similar to other secondary filtering pages.
    priority = 0.6

    def items(self):
        # Returns a QuerySet of all Seasonality objects.
        return Seasonality.objects.all().order_by('name')

    def lastmod(self, obj):
        # Uses the 'updated_at' field from the Seasonality model.
        return obj.updated_at

    def location(self, obj):
        # Generates the absolute URL using the slug.
        # NOTE: This requires the URL pattern 'ads:seasonality_detail'
        # which should accept the slug of the Seasonality object.
        try:
            return reverse('ads:seasonality_detail', kwargs={'slug': obj.slug})
        except Exception:
            # Fallback if the URL pattern is missing or the slug is invalid
            return None

class PriceRangeSitemap(Sitemap):
    # Set changefreq and priority for price range listing pages
    changefreq = "weekly"
    priority = 0.6

    def items(self):
        # Return all objects from the PriceRange model, ordered by range_name
        return PriceRange.objects.all().order_by('range_name')

    def lastmod(self, obj):
        # Find the last modification date of the newest ad associated with this price range
        # This uses the related_name='ads' defined on the ForeignKey in your Ad model
        latest_ad = obj.ads.order_by('-updated_at').first()
        '''
        if latest_ad:
            return latest_ad.updated_at
        return None
        '''
        return latest_ad.updated_at if latest_ad else None

    def location(self, obj):
        return reverse('ads:price_range_detail', kwargs={'slug': obj.slug})

class ApplicationConditionSitemap(Sitemap):
    """
    Sitemap generator for all Application Condition detail pages
    (High Performance, GDPR Compliance, etc.).
    """
    # These pages change when items are added or updated. Weekly is a good default.
    changefreq = "weekly"

    # Priority is similar to other secondary filtering pages.
    priority = 0.6

    def items(self):
        """Returns all active ApplicationCondition objects, ordered by display rank."""
        # Use the ordering defined in the model/admin
        return ApplicationCondition.objects.filter(is_active=True).order_by('order_level', 'condition_name')

    def lastmod(self, obj):
        """
        Finds the last modification date of the newest ad associated with this condition.
        NOTE: 'conditioned_ads' must match the related_name on the FK in your Ad model.
        """
        # Find the most recently updated ad/product linked to this condition
        latest_ad = obj.conditioned_ads.order_by('-updated_at').first()

        # Return the update time if an ad exists, otherwise None
        return latest_ad.updated_at if latest_ad else None

    def location(self, obj):
        """
        Generates the absolute URL using the 'application_condition_detail' URL pattern.
        """
        # NOTE: This requires the URL pattern 'ads:application_condition_detail' to exist
        try:
            return reverse('ads:application_condition_detail', kwargs={'slug': obj.slug})
        except Exception:
            # Fallback for error handling (e.g., missing URL definition)
            return None

class TextPreferenceSitemap(Sitemap):
    # Set changefreq and priority for this group of listing pages
    changefreq = "weekly"
    priority = 0.6

    def items(self):
        # Return all objects from the TextPreference model
        return TextPreference.objects.all()

    def lastmod(self, obj):
        # Find the last modification date of the newest ad/product associated with this preference.
        # The related_name defined in the Ad/Product model is 'products_with_preference'
        latest_product = obj.products_with_preference.order_by('-updated_at').first()
        if latest_product:
            return latest_product.updated_at
        return None

    def location(self, obj):
        # Use the name of the URL pattern you defined for this view
        # The slug is used to build the URL
        return reverse('ads:text_preference_detail', kwargs={'slug': obj.slug})

class FunctionalitySitemap(Sitemap):
    """
    Sitemap generator for all Functionality detail pages
    (e-commerce, work-efficiency, wellness, etc.).
    """
    # These pages change when items are added or updated. Weekly is a good default.
    changefreq = "weekly"

    # Priority is similar to other secondary filtering pages.
    priority = 0.6

    def items(self):
        """Returns all active Functionality objects, ordered by name."""
        # Use the ordering defined in the model's Meta: functionality_name
        return Functionality.objects.filter(is_active=True).order_by('functionality_name')

    def lastmod(self, obj):
        """
        Finds the last modification date of the newest ad/product associated with this functionality.
        NOTE: 'functional_products' must match the related_name on the FK/M2M field in your Ad/Product model.
        """
        # Find the most recently updated ad/product linked to this functionality
        # Assumes the related objects have an 'updated_at' field.
        try:
            latest_product = obj.functional_products.order_by('-updated_at').first()
        except AttributeError:
            # Handle the case where 'functional_products' is not the correct related_name
            # You might want to log this error.
            return obj.updated_at # Fallback to the functionality object's own update time

        # Return the update time if a related product/ad exists, otherwise use the Functionality's update time
        return latest_product.updated_at if latest_product else obj.updated_at

    def location(self, obj):
        """
        Generates the absolute URL using the 'functionality_detail' URL pattern.
        """
        # NOTE: Assumes the URL pattern name is 'ads:functionality_detail'
        # (if your urls are namespaced under 'ads')
        try:
            return reverse('ads:functionality_detail', kwargs={'slug': obj.slug})
        except Exception:
            # Fallback for error handling (e.g., missing URL definition)
            # You might want to log the exception here
            return None

class TargetAudienceSitemap(Sitemap):
    """
    Sitemap generator for all Target Audience detail pages
    (students, small-business-owners, seniors, etc.).
    """
    # These pages change when items are added or updated. Weekly is a good default.
    changefreq = "weekly"

    # Priority is similar to other secondary filtering pages.
    priority = 0.6

    def items(self):
        """Returns all active TargetAudience objects, ordered by name."""
        # Returns all active TargetAudience objects, ordered by name
        return TargetAudience.objects.filter(is_active=True).order_by('audience_name')

    def lastmod(self, obj):
        """
        Finds the last modification date of the newest ad/product associated with this audience.
        NOTE: 'products_by_audience' must match the related_name on the FK/M2M field in your Ad/Product model.
        """
        # Find the most recently updated ad/product linked to this audience
        # Assumes the related objects have an 'updated_at' field.
        try:
            # IMPORTANT: Use the related_name defined earlier: 'products_by_audience'
            latest_product = obj.products_by_audience.order_by('-updated_at').first()
        except AttributeError:
            # Fallback to the audience object's own update time if the related_name is wrong
            return obj.updated_at

        # Return the update time if a related product/ad exists, otherwise use the TargetAudience's update time
        return latest_product.updated_at if latest_product else obj.updated_at

    def location(self, obj):
        """
        Generates the absolute URL using the 'target_audience_detail' URL pattern.
        """
        # NOTE: Assumes the URL pattern name is 'ads:target_audience_detail'
        try:
            return reverse('ads:target_audience_detail', kwargs={'slug': obj.slug})
        except Exception:
            # Fallback for error handling (e.g., missing URL definition)
            return None

class OperatingSystemSitemap(Sitemap):
    """
    Sitemap generator for OperatingSystem detail pages.
    """
    # OS pages are important, but maybe not top priority.
    changefreq = "monthly"
    priority = 0.8

    def items(self):
        # Returns all active OperatingSystem objects, ordered by name/version.
        return OperatingSystem.objects.filter(is_active=True).order_by('name', 'version')

    def lastmod(self, obj):
        # Uses the 'updated_at' field from the OperatingSystem model.
        return obj.updated_at

    def location(self, obj):
        # Generates the absolute URL using the primary key (pk) as the slug.
        # NOTE: Assumes your 'os_detail' URL pattern uses the primary key or
        # a field that resolves to the primary key as the slug, e.g.,
        # path('os/<slug:slug>/', views.OperatingSystemDetailView.as_view(), name='os_detail'),
        # where the slug is the OS ID.
        try:
            # We use 'pk' here, matching the logic established in the view kwargs={'slug': obj.pk}),
            return reverse('ads:os_detail', kwargs={'slug': obj.slug})
        except Exception:
            return None


class ComputerComponentSitemap(Sitemap):
    """
    Sitemap generator for ComputerComponent detail pages.
    """
    # Component pages are typically highly specific and may change more often due to price/specs.
    changefreq = "weekly"
    priority = 0.9

    def items(self):
        # Returns all active ComputerComponent objects, ordered by category/name.
        return ComputerComponent.objects.filter(is_active=True).order_by('name')

    def lastmod(self, obj):
        # Uses the 'updated_at' field from the ComputerComponent model.
        return obj.updated_at

    def location(self, obj):
        # Generates the absolute URL using the unique model_number field as the slug.
        # NOTE: This relies on the 'component_detail' URL pattern being set up
        # to look up by this slug field, e.g.,
        # path('components/<slug:slug>/', views.ComputerComponentDetailView.as_view(), name='component_detail'),
        try:
            # We use 'model_number' as the slug, matching the view's slug_field
            return reverse('ads:component_detail', kwargs={'slug': obj.slug})
        except Exception:
            return None

class DeviceCompatibilitySitemap(Sitemap):
    """Generates sitemap entries for Device Compatibility detail pages."""
    changefreq = "weekly"
    priority = 0.6

    def items(self):
        # Return all objects from the DeviceCompatibility model
        return DeviceCompatibility.objects.all()

    def lastmod(self, obj):
        # Return the last modification date of the newest compatible product
        latest_product = obj.compatible_products.order_by('-updated_at').first()
        if latest_product:
            return latest_product.updated_at
        return obj.updated_at # Fallback to the compatibility object's own update time

    def location(self, obj):
        # Use the URL pattern name defined in ads/urls.py
        return reverse('ads:device_compatibility_detail', kwargs={'slug': obj.slug})

class ApplicationPerformanceManagementSitemap(Sitemap):
    # Set changefreq and priority for APM classification listing pages
    changefreq = "weekly"
    priority = 0.6

    def items(self):
        # Return all objects from the ApplicationPerformanceManagement model
        return ApplicationPerformanceManagement.objects.all()

    def lastmod(self, obj):
        # Assuming you want the last modification date of the newest related transaction/metric
        # based on the related_name='transactions' defined in the ForeignKey section.
        latest_transaction = obj.transactions.order_by('-updated_at').first()
        if latest_transaction:
            # Assuming the related transaction/metric model has an 'updated_at' field
            return latest_transaction.updated_at
        return obj.updated_at # Fallback to the classification object's own update time

    def location(self, obj):
        # Use the name of the URL pattern defined for the detail view
        # (based on the URL structure in previous responses: 'apm-class/<slug:slug>/')
        return reverse('ads:apm_classification_detail', kwargs={'slug': obj.slug})


class SpecialFeatureSitemap(Sitemap):
    # Set changefreq and priority for feature listing pages
    changefreq = "weekly"
    priority = 0.6 # Use the same priority as Availability

    def items(self):
        # 1. Return all objects from the SpecialFeature model
        return SpecialFeature.objects.all()

    def lastmod(self, obj):
        # 2. Traverse the relationship to find the newest related ad/item.
        # This assumes the reverse related_name is 'ads' (as established earlier).
        latest_ad = obj.ads.order_by('-updated_at').first()

        if latest_ad:
            return latest_ad.updated_at
        return None

    def location(self, obj):

        return reverse('ads:special_feature_detail', kwargs={'slug': obj.slug})

class RuntimeStabilitySitemap(Sitemap):
    # Set changefreq and priority
    changefreq = "weekly"
    priority = 0.6

    def items(self):
        # 1. Return all objects from the RuntimeStability model
        return RuntimeStability.objects.all()

    def lastmod(self, obj):
        # 2. Find the newest related ad/item to determine last modification time.
        # This assumes the reverse related_name is 'ads'.
        latest_ad = obj.ads.order_by('-updated_at').first() # Assuming Ad has 'updated_at'

        #if latest_ad:
        #    return latest_ad.updated_at
        #return None
        return latest_ad.updated_at if latest_ad else obj.updated_at

    def location(self, obj):
        # 3. Use the URL name defined in urls.py
        return reverse('ads:stability_detail', kwargs={'slug': obj.slug})

class NavigationalQualitySitemap(Sitemap):
    # Set changefreq and priority (similar to Stability, perhaps slightly lower)
    changefreq = "weekly"
    priority = 0.5

    def items(self):
        # 1. Return all objects from the NavigationalQuality model
        # Assuming NavigationalQuality model is defined and accessible
        return NavigationalQuality.objects.all()

    def lastmod(self, obj):
        # 2. Find the newest related ad/item to determine last modification time.
        # FIX: We use 'quality_ads' here to resolve the previous 'ads' or 'ad_set' error.
        # This assumes the ForeignKey on the Ad model uses related_name='quality_ads'.

        # Use the related manager to find the most recently updated Ad associated with this metric
        # Assuming the related Ad model has an 'updated_at' field
        latest_ad = obj.ads.order_by('-updated_at').first()

        if latest_ad:
            return latest_ad.updated_at

        # If no related ads exist, use the NavigationalQuality object's own updated_at field as a fallback
        # This fallback prevents the command from failing if the reverse relationship is empty.
        return obj.updated_at

    def location(self, obj):
        # 3. Use the URL name defined in urls.py
        # Uses the URL name defined previously: 'navigational_quality_detail'
        return reverse('ads:navigational_quality_detail', kwargs={'slug': obj.slug})

class NetworkMetricSitemap(Sitemap):
    # Set changefreq and priority (Slightly higher priority than base)
    changefreq = "weekly"
    priority = 0.7

    def items(self):
        # Return all objects from the NetworkMetric model
        return NetworkMetric.objects.all()

    def lastmod(self, obj):
        # Find the newest related ad/item to determine last modification time.
        # This assumes the reverse related_name is 'ads' and Ad has 'updated_at'.
        latest_ad = obj.ads.order_by('-updated_at').first()

        # Return the ad's update time, or the metric's update time if no ads exist
        return latest_ad.updated_at if latest_ad else obj.updated_at

    def location(self, obj):
        # Use the URL name defined in urls.py
        return reverse('ads:network_metric_detail', kwargs={'slug': obj.slug})

class ScalabilityOptionSitemap(Sitemap):
    # Set changefreq and priority for search engines
    changefreq = "weekly"
    priority = 0.7

    def items(self):
        # Return all objects from the ScalabilityOption model
        return ScalabilityOption.objects.all()

    def lastmod(self, obj):
        # Find the newest related ad/item to determine last modification time.
        # This assumes the reverse related_name is 'ads' and Ad has 'updated_at'.
        latest_ad = obj.ads.order_by('-updated_at').first()

        # Return the ad's update time, or the option's update time if no ads exist
        return latest_ad.updated_at if latest_ad else obj.updated_at

    def location(self, obj):
        # Use the URL name defined in urls.py (e.g., 'ads:scalability_option_detail')
        return reverse('ads:scalability_option_detail', kwargs={'slug': obj.slug})

# --------------------------
# 2. NEW Sitemap for Categories/Landing Pages
# --------------------------
class CategorySitemap(Sitemap):
    # Set defaults for all category URLs
    changefreq = "weekly"
    priority = 0.6

    # 1. This method returns the queryset of Category objects
    def items(self):
        # We use prefetch_related here to avoid N+1 queries when building the HTML sitemap
        # (though it's not strictly necessary for the XML sitemap here)
        return Category.objects.all().order_by('name').prefetch_related('media')

    # 3. This method is used to build the final URL (the <loc> tag)
    # It should return the result of reverse() for your category detail/list view
    def location(self, item):
        # Replace 'ads:category_detail' with the actual name of your URL pattern
        # that handles category display. It should accept the category slug.
        return reverse('ads:category_detail', kwargs={'category_path': item.slug})
        # return reverse('ads:category_detail', kwargs={'slug': obj.slug}) # fix

   # def __str__(self):
        # This is what Django will display if you just use {{ category }} in the template
   #     return self.title

# --------------------------
# 2. Sitemap for Static URLs (e.g., About, Contact, Terms)
# --------------------------
class StaticSitemap(Sitemap):
    changefreq = "monthly"
    priority = 0.5

    def items(self):
        # The items here are the *names* of the URL patterns defined in your urls.py

# 1. Start with the list of all found URL names
        resolver = get_resolver()
        url_names = [
                name
                for name, url_pattern in resolver.reverse_dict.items()
                if not callable(name)
                and not str(name).startswith('admin:')
                # Fixes i18n
                and not str(name).startswith('set_language')
                # Fixes password reset/change/complete
                and not str(name).startswith('password_')
                # Fixes base login/logout if needed
                and not str(name).endswith('login')
                and not str(name).endswith('logout')
                # CRITICAL FIX: Exclude CAPTCHA URLs (current crash culprit)
                and not str(name).startswith('captcha-') # <--- ADDED: Fixes captcha-audio, captcha-image, etc.
            ]

        if 'home' not in url_names:
            url_names.append('home')

        # 2. Add the critical redirect URL name manually
        # This forces the sitemap to process 'appointment_root'
        if 'appointment_root' not in url_names:
            url_names.append('appointment_root')

    # 3. CRITICAL: Check for and remove the problematic 'site_path' or any other non-existent name
        # You must have hardcoded 'site_path' somewhere, or it's a byproduct of the merge.
        if 'site_path' in url_names:
            url_names.remove('site_path')


        # CRITICAL REMINDER: Your urls.py must be fixed to have unique names.
        # List of *unique* URL names from your provided urls.py:
        return [
            # Main navigation pages
            'home',
            'all', # Index/Ad list
            'browse',

            # Static/Info Pages
            #'firm_details',
            'feedback_form',
            'web_form_assertion',
            'coding_variations',
            'microservices_peculiarities',
            #'programming_features',
            'developer_features',
            #'coding_requirements',
            'components_specification',
            'animated_graphics',
            'metrics_iot',
            'goods_delivery',
            'issues_scope',
            'threed_graphics',
            'sticky_timetable',
                'javaapp_version_one',
                'javaapp_version_onepointone',
                'javaapp_version_two',
                'javaapp_version_twopointone',
            'customize',
            'scraper',
            'context_prompt',
            'context_prompt_2',
            'fine_tuning',
            'fine_tuning_2',
            'simple_rag',
            'optimized_rag',
            'pos_tagging',
            'vectorization',
            #'programs_programming',
            'statements_and_conditions',
            #'software_developer_certificate',
            'browser_files',
            'terms_of_use',
            'third_party_ads',
            'gdpr_compliance',
            'wcag_compliance',
            'user_registration',
            'customer_profile',
            'product_quality_review',
            'workflow',
            'newsletter_subscription',
            'vendor_submission',
            'bonus_checker',
            'questionnaire',
            'it_subsection_post',
            'product_inventory',
            'gdpr_feedback',
            'opt_out_form',
            'wcag_observe',
            #'confidentiality_terms',
            #'statistics',
            'cart_detail',
            'checkout_form',
            'payment_form',
            'order_complete',
            'order_history',
            'chart_view',
            'chart_combined_view',
            'chart_animation_view',
            'table_interface',
            'ajax_table_interface',
            'about',
            'external_services_view',
            'ml_services_view',
            'ml_services_view_2',

            #('appointment_request', {'pk': 1}),
            # temporary exlude
            #('appointment_request', {'pk': 1}),
        ]

    #def location(self, item):
        # Look up the URL using the name defined in the items list
        ####return reverse(item)
        #return reverse(f'ads:{item}')


    def location(self, item):
            # 1. Check if the item is a tuple (a parameterized URL)
            if isinstance(item, tuple):
                url_name, kwargs = item
                # Use the actual name, and pass kwargs explicitly
                return reverse(f'ads:{url_name}', kwargs=kwargs)

            # 3. If it's a regular static URL name (string), use the namespace
            return reverse(f'ads:{item}')

    def lastmod(self, obj):
        # Manual last modification date for static content
        return datetime(2025, 9, 1)

# ----------------------------------------------------------------------

    def _group_static_urls(self, urls, final_sitemap):
        """Helper to group static URLs based on your predefined names."""

        # This dictionary defines the groups and the list of names/paths within them.
        # 'software_developer_certificate'
        grouped_url_names = {
                    _("Main Navigation"): ['home', 'all', 'browse', 'cart_detail', 'order_history', 'statistics'],

                    _("Documentation & Observability"): [
                        'microservices_peculiarities', 'programming_features', 'developer_features', 'components_specification',
                        'customize',
                        'scraper',
                        'context_prompt',
                        'context_prompt_2',
                        'fine_tuning',
                        'fine_tuning_2',
                        'simple_rag',
                        'optimized_rag',
                        'pos_tagging',
                        'vectorization',
                        'confidentiality_terms'
                    ],

                    _("Saas Engineering & Services"): [
                        'feedback_form', 'web_form_assertion', 'coding_variations',
                                    'microservices_peculiarities',
                        'developer_features',
                        'components_specification',
                        'animated_graphics',
                        'metrics_iot',
                        'goods_delivery',
                        'issues_scope',
                        'threed_graphics',
                        'sticky_timetable',

                        #'coding_requirements',
                        'programs_programming',
                    ],

                    _("Specification"): [
                'javaapp_version_one',
                'javaapp_version_onepointone',
                'javaapp_version_two',
                'javaapp_version_twopointone',
                                ],

                    _("Booking & Services"): [
                        # CRITICAL: This MUST be the name used in the tuple in items()

                        'appointment_request',
                        # Keep other related names for robustness if needed
                        'appointment_root',
                        '/appointment/',
                        'ads:appointment_root',
                    ],

                    _("Checkout Flow"): ['checkout_form', 'payment_form', 'order_complete', 'user_registration',
            'customer_profile',
            'product_quality_review',
            'workflow',
            'newsletter_subscription',
            'vendor_submission',
            'bonus_checker',
            'questionnaire',
            'it_subsection_post',
            'product_inventory',
            'gdpr_feedback',
            'opt_out_form',
            'wcag_observe'],

                    _("Data & Visualization"): [
                        'chart_view',
                        'chart_combined_view',
                        'chart_animation_view',
                        'table_dashboard',
                        'ajax_table_dashboard',
                        'about',
                        'external_services_view',
                        'ml_services_view',
                        'ml_services_view_2',
                    ],
                }



        # --- CORE GROUPING LOGIC IMPLEMENTATION ---

        # 1. Initialize the final grouped dictionary structure
        grouped_output = {k: [] for k in grouped_url_names.keys()}

        for url_item in urls:
            # Get the item's name (the original string or tuple from items())
            match_value = url_item.get('item') or url_item.get('location')

            # 2. CRITICAL FIX: Handle the tuple structure from parameterized URLs
            if isinstance(match_value, tuple):
                match_value = match_value[0]  # Extracts the name string: 'appointment_request'

            # Handle namespaces (e.g., stripping 'ads:')
            if ':' in str(match_value):
                match_value = match_value.split(':')[-1]

            # Check if the location is just '/'
            if url_item.get('location') == '/':
                match_value = 'home'

            match_value = str(match_value).lower().strip()

            # If the item has a value to check
            if match_value:
                for group_name, url_name_list in grouped_url_names.items():

                    # Check if the extracted value (name or path) is in the group's list
                    if match_value in url_name_list:

                        # 3. Set the Display Title for the HTML Sitemap
                        if match_value == 'appointment_request':
                            url_item['title'] = _('Appointment Request (ID 1)')
                        elif match_value == 'appointment_root':
                            url_item['title'] = _('Appointment Landing Page')
                        else:
                            # For all other static items, convert 'snake_case_name' to 'Snake Case Name'
                            item_name = str(match_value)
                            url_item['title'] = ' '.join(item_name.split('_')).title()

                        # Found a match! Add the entire URL object to the group
                        grouped_output[group_name].append(url_item)
                        # Stop searching groups for this URL
                        break

        # Update the final_sitemap context variable for the template
        final_sitemap.update(grouped_output)



# --------------------------
# 3. NEW Sitemap for User Category Preferences (DYNAMIC - for a logged-in user's sitemap)
# --------------------------

"""
class UserCategoryPreferenceSitemap(Sitemap):
    # These pages are typically user-facing/private, so the sitemap for them
    # would only be useful for internal debugging or a custom "My Favorites" list.
    # We set a very low priority and changefreq as these are not for public SEO.
    changefreq = "never"
    priority = 0.1

    def items(self):
        # IMPORTANT: This XML sitemap will list ALL preferences for ALL users.
        # For a standard public XML sitemap, this is usually NOT desirable.
        # However, for demonstration, we list all of them.
        # We only want 'Favorite' categories to show up in a public sitemap.
        return UserCategoryPreference.objects.filter(is_favorite=True).select_related('category').order_by('category__name')

    def lastmod(self, obj):
        # Use the preference creation date as the modification date
        return obj.created_at

    def location(self, obj):
        # The location should point to the category page of the favorited category
        # NOT a separate preference page, as the preference is just a status.
        return reverse('ads:category_detail', kwargs={'slug': obj.category.slug})
"""
# --------------------------
# The final dictionary required by STATICSITEMAPS_ROOT_SITEMAP
# --------------------------
sitemaps = {
    # This replaces 'posts' and 'products' from your original snippet
    'ads': AdSitemap(),

    'categories': CategorySitemap(),

    'top_favorites': TopAdsSitemap(),
    'popularity': PopularitySitemap(),
    'availability': AvailabilitySitemap(),
    'highlight_stages': HighlightStageSitemap(),
    'seasonality': SeasonalitySitemap(),
    'price_range': PriceRangeSitemap(),
    'application_condition': ApplicationConditionSitemap(),
    'text_preference': TextPreferenceSitemap(),
    'functionality': FunctionalitySitemap(),
    'target_audience': TargetAudienceSitemap(),
    'operating_system': OperatingSystemSitemap(),
    'computer_component': ComputerComponentSitemap(),
    'device_compatibility': DeviceCompatibilitySitemap(),
    'apm_classification': ApplicationPerformanceManagementSitemap(),
    'special_features': SpecialFeatureSitemap(),
    'stability_options': RuntimeStabilitySitemap(),
    'navigational_quality': NavigationalQualitySitemap(),
    'network_metrics': NetworkMetricSitemap(),
    'scalability_options': ScalabilityOptionSitemap(),

    #'user_preferences': UserCategoryPreferenceSitemap(),
    # The sitemap for all the static views
    'static': StaticSitemap(),
}

sitemaps_dictionary = sitemaps #name 'sitemaps_dictionary'