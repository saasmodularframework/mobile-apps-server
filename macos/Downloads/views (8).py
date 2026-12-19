#from django.utils.translation import gettext as _
import base64
from ads.utils import generate_certificate_graph, generate_blazor_components_graph, generate_java_rmi_architecture_graph, generate_db_socket_architecture_graph, generate_websocket_rpc_architecture_graph, generate_swiftui_udp_architecture_graph, generate_rtsp_rtp_streaming_graph, generate_php_mongodb_socket_graph, generate_java_rest_api_cluster_graph, generate_flutter_ajax_nested_table_graph, generate_redux_async_thunk_graph, generate_dotnet_grpc_protobuf_graph, generate_expo_fetch_pipeline_graph
import re
import requests
from django.utils import translation
from django.conf import settings
from django.http import HttpResponse, HttpResponseRedirect

from django.views.generic import ListView, View #for filter
from django_filters.views import FilterView #for filter
from .filters import AdFilter #for filter
from django.db.models import Count #for filter


from django.shortcuts import render, get_object_or_404, redirect
from django.views.generic import DetailView, View, TemplateView
from django.urls import reverse_lazy, reverse
from django.http import HttpResponse
from django.views import View
from django.views.generic.edit import CreateView, UpdateView, DeleteView
from django.core.paginator import Paginator
from django.db.models import Q

from django.utils.decorators import method_decorator
from django.views.decorators.csrf import csrf_exempt
from django.forms import inlineformset_factory  # Import inlineformset_factory for images
from ads.models import Ad, Comment, Fav, AdVideo, AdImage, VisitorLog  # Add AdVideo here
from ads.forms import CreateForm, CommentForm
from django.contrib.auth.mixins import LoginRequiredMixin
from ads.owner import OwnerListView, OwnerDetailView, OwnerCreateView, OwnerUpdateView, OwnerDeleteView
from django.contrib.humanize.templatetags.humanize import naturaltime
from django.views.generic.base import TemplateView

#for translation
from django.utils.translation import activate
#from django.shortcuts import redirect
#from django.urls import reverse
#from django.shortcuts import render
from django.db.utils import IntegrityError

from django.contrib.auth.decorators import login_required # video
from django.template.defaultfilters import slugify #added after slugify
from wsgiref.util import FileWrapper # for videos

from django_filters.views import FilterView
from .filters import AdFilter

#cart
import json
from django.http import JsonResponse, Http404
from django.views.decorators.http import require_POST

#checkout
from django.views.generic.edit import FormView
from django.views.generic import FormView
from django import forms
# Import your Order models
from ads.models import Order, OrderItem
# Import your cart helper functions
#from ads.views import get_cart, calculate_cart_total

#handle AJAX requests
from decimal import Decimal
from django.template.loader import render_to_string
from django.contrib.auth.decorators import login_required

# --- REQUIRED MODEL IMPORTS ---
# This line correctly imports your models from the same directory's models.py
from .models import Ad, UserCategoryPreference, Category, Order, OrderItem, Availability, HighlightStage, Seasonality, PriceRange, ApplicationCondition, TextPreference, Functionality, Popularity, TargetAudience, OperatingSystem, ComputerComponent, DeviceCompatibility, ApplicationPerformanceManagement, SpecialFeature, RuntimeStability, NavigationalQuality, NetworkMetric, ScalabilityOption
from django.contrib.auth.models import User # Required for Order.user ForeignKey
from django.contrib.auth.mixins import LoginRequiredMixin # Needed if you use LoginRequiredMixin
# ------------------------------

#from .sitemaps import sitemaps, StaticSitemap, CategorySitemap
from .sitemaps import sitemaps_dictionary as sitemaps, StaticSitemap, CategorySitemap

from django.db import models # <-- CRITICAL for models.Count


from django.utils import timezone #recapture



# ads/views.py - Corrected and Consolidated

from django.shortcuts import render
from django.http import JsonResponse
from django.views.decorators.http import require_http_methods
from django.views.decorators.csrf import csrf_exempt
from chartjs.views.lines import BaseLineChartView
from .models import ApplicationLanguage, LanguageDependency, Application
from django.core.management import call_command
import logging

logger = logging.getLogger(__name__)

# --- MAIN VIEW FOR INITIAL TEMPLATE RENDERING ---
# ----------------------------------------------------------------------

def chart_view(request):
    """
    Renders the template and passes both 2D (chart_data) and 3D (graph_data)
    visualization data directly in the context for initial page load.
    """
    language_counts_qs = ApplicationLanguage.objects.all().order_by('-application_count')

    # --- 1. Data for 2D Language Count Chart ---
    chart_data = list(language_counts_qs.values('language_name', 'application_count'))

    # --- 2. Data for 3D Dependency Graph ---
    nodes = []
    for i, lang in enumerate(language_counts_qs):
        nodes.append({
            'id': lang.language_name,
            'name': lang.language_name,
            'count': lang.application_count,
            'group': i + 1
        })

    links = [
        {
            'source': dep.source_language.language_name,
            'target': dep.target_language.language_name,
            # Ensure 'value' is float for predictable JSON serialization
            'value': float(dep.strength)
        }
        for dep in LanguageDependency.objects.all().select_related('source_language', 'target_language')
    ]

    graph_data_dict = {
        'nodes': nodes,
        'links': links,
    }

    # --- 3. Context ---
    context = {
        'chart_data': chart_data,
        'graph_data': graph_data_dict,
    }

    return render(request, 'ads/chart_interface.html', context)

# ----------------------------------------------------------------------
# AJAX API ENDPOINTS
# ----------------------------------------------------------------------

@csrf_exempt
def chart_2d_data_api(request):
    """
    API endpoint for 2D language count data (used for AJAX reloads).
    NOTE: Output structure aligned with BaseLineChartView for easier Chart.js setup.
    """
    try:
        languages_qs = ApplicationLanguage.objects.all().order_by('-application_count')

        labels = [lang.language_name for lang in languages_qs]
        data = [[lang.application_count for lang in languages_qs]]

        return JsonResponse({
            'labels': labels,
            'data': data,
            'providers': ["Application Count"]
        })
    except Exception as e:
        logger.exception("Error in 2D data API")
        return JsonResponse({
            'labels': [],
            'data': [[]],
            'error': str(e)
        }, status=500)


@csrf_exempt
def chart_3d_data_api(request):
    """
    API endpoint for 3D visualization data (used for AJAX reloads).
    """
    try:
        languages_qs = ApplicationLanguage.objects.all().order_by('-application_count')

        # 1. Define Nodes
        nodes = []
        for i, lang in enumerate(languages_qs):
            nodes.append({
                'id': lang.language_name,
                'name': lang.language_name,
                'count': lang.application_count,
                'group': i + 1
            })

        # 2. Define Links
        links = [
            {
                'source': dep.source_language.language_name,
                'target': dep.target_language.language_name,
                'value': float(dep.strength),
            }
            for dep in LanguageDependency.objects.all().select_related('source_language', 'target_language')
        ]

        return JsonResponse({
            'nodes': nodes,
            'links': links
        })
    except Exception as e:
        logger.exception("Error in 3D data API")
        return JsonResponse({
            'nodes': [],
            'links': [],
            'error': str(e)
        }, status=500)


@require_http_methods(["POST"])
@csrf_exempt
def load_data_api(request):
    """Triggers the 'load_sample_data' management command."""
    try:
        call_command('load_sample_data', verbosity=0)
        nodes_count = ApplicationLanguage.objects.count()
        links_count = LanguageDependency.objects.count()
        return JsonResponse({
            'status': 'success',
            'message': f'Sample data loaded successfully. {nodes_count} languages and {links_count} dependencies created.',
            'nodes_created': nodes_count,
            'links_created': links_count,
        }, status=200)
    except Exception as e:
        logger.exception("Error running load_sample_data command via API.")
        return JsonResponse({
            'status': 'error',
            'message': f'Failed to load sample data: {str(e)}'
        }, status=500)


from django.db.models import Avg, F, Value
from django.db.models.functions import Coalesce

@csrf_exempt
def chart_dual_data_api(request):
    """
    API endpoint for Dual Chart data (e.g., Language Count vs. Average Dependency Strength).
    Output structure is customized for a dual-axis chart (like Chart.js combination chart).
    """
    try:
        # 1. Fetch all languages ordered by count
        languages_qs = ApplicationLanguage.objects.all().order_by('-application_count')

        # 2. Calculate the average incoming dependency strength for each language
        # Use select_related to join LanguageDependency
        dependency_stats = LanguageDependency.objects.values(
            'target_language__language_name'
        ).annotate(
            avg_strength=Avg('strength')
        )

        # Convert dependency stats into a dictionary for fast lookup
        strength_map = {item['target_language__language_name']: item['avg_strength'] for item in dependency_stats}

        # 3. Structure the final data for two charts
        labels = []
        count_data = []      # Dataset 1: Application Count (e.g., Bar)
        strength_data = []   # Dataset 2: Avg Dependency Strength (e.g., Line)

        for lang in languages_qs:
            labels.append(lang.language_name)
            count_data.append(lang.application_count)

            # Get strength, default to 0.0 if no incoming dependencies exist
            strength = strength_map.get(lang.language_name, 0.0)
            strength_data.append(round(strength, 2)) # Round to 2 decimals for cleaner display

        return JsonResponse({
            'labels': labels,
            'datasets': [
                {
                    'label': 'Application Count',
                    'data': count_data,
                    'yAxisID': 'y-count'
                },
                {
                    'label': 'Avg Dependency Strength',
                    'data': strength_data,
                    'yAxisID': 'y-strength'
                }
            ]
        })
    except Exception as e:
        logger.exception("Error in Dual Chart data API")
        return JsonResponse({
            'labels': [],
            'datasets': [],
            'error': str(e)
        }, status=500)


from django.db.models import Sum, F

@csrf_exempt
def heatmap_data_api(request):
    """
    API endpoint for Heatmap data: Source Language vs. Target Language Strength.
    The data structure is a list of objects suitable for a matrix visualization.
    """
    try:
        # Get all unique languages for the X and Y axes
        languages_qs = ApplicationLanguage.objects.all().order_by('language_name')
        language_names = [lang.language_name for lang in languages_qs]

        # Calculate the total strength of dependencies between all language pairs
        # This will be used to generate the score/color for each cell (Source x Target)
        dependency_matrix = (
            LanguageDependency.objects
            .values(
                source_lang_name=F('source_language__language_name'),
                target_lang_name=F('target_language__language_name')
            )
            .annotate(
                total_strength=Sum('strength')
            )
        )

        # Determine the maximum strength for normalization (optional, but good for consistent heatmap color scaling)
        max_strength = dependency_matrix.aggregate(max_val=Coalesce(Sum('strength'), Value(0.1)))['max_val']
        max_strength = max(max_strength, 0.1) # Avoid division by zero

        # Format data for JSON response
        heatmap_data = []
        for dep in dependency_matrix:
            # Normalize strength to a score between 0 and 100 for color mapping
            normalized_score = (dep['total_strength'] / max_strength) * 100

            heatmap_data.append({
                'source': dep['source_lang_name'],
                'target': dep['target_lang_name'],
                'score': round(normalized_score, 2)
            })

        return JsonResponse({
            'languages': language_names,
            'data': heatmap_data
        })

    except Exception as e:
        logger.exception("Error in Heatmap data API")
        return JsonResponse({
            'languages': [],
            'data': [],
            'error': str(e)
        }, status=500)


# This class is now redundant if you use the custom chart_2d_data_api,
# but is kept here if you use django-chartjs for other purposes.
class ApplicationCountLineChartJSONView(BaseLineChartView):
    def get_labels(self):
        languages = ApplicationLanguage.objects.all().order_by('-application_count')
        return [lang.language_name for lang in languages] if languages.exists() else ["No Data"]

    def get_data(self):
        languages = ApplicationLanguage.objects.all().order_by('-application_count')
        return [[lang.application_count for lang in languages]] if languages.exists() else [[0]]

    def get_providers(self):
        return ["Application Count"]


@csrf_exempt
def chart_3d_scatter_data_api(request):
    """
    API endpoint for 3D Scatter Plot data.
    X = Application Size (MB), Y = Open Issues (Count), Z = Application Age (Years)
    """
    try:
        # Fetch applications, ensuring required fields are present and pre-fetching the language name
        applications_qs = Application.objects.filter(
            size_mb__isnull=False,
            open_issues_count__isnull=False,
            age_years__isnull=False
        ).select_related('primary_language').order_by('name')

        # Prepare the data list for the JSON response
        scatter_data = []
        for app in applications_qs:
            # Determine the language name for grouping/color
            language_name = app.primary_language.language_name if app.primary_language else 'Other'

            scatter_data.append({
                # X-axis: Application Size (MB)
                'x': app.size_mb,
                # Y-axis: Open Issues (Count)
                'y': app.open_issues_count,
                # Z-axis: Application Age (Years)
                'z': app.age_years,
                # Metadata for tooltips
                'name': app.name,
                # Group for coloring scatter points by language
                'group': language_name,
            })

        return JsonResponse(scatter_data, safe=False)

    except NameError:
        error_msg = "Model 'Application' not found. Check model definitions."
        logger.error(error_msg)
        return JsonResponse({'error': error_msg}, status=500)

    except Exception as e:
        logger.exception("Error in 3D Scatter Plot data API")
        return JsonResponse({
            'error': f'Failed to fetch 3D scatter data: {str(e)}'
        }, status=500)


from .models import SketchfabModel

def chart_combined_view(request):
    """NEW: Combined 3D visualization with ForceGraph3D and Sketchfab models"""
    sketchfab_models = SketchfabModel.objects.filter(is_public=True)

    breadcrumbs = [
            {'name': 'VISUALIZATION DASHBOARD', 'path': '#'}
        ]

    context = {
        'sketchfab_models': sketchfab_models,
        'default_model': sketchfab_models.first() if sketchfab_models else None,
        'breadcrumbs': breadcrumbs,
    }
    return render(request, 'ads/visualization.html', context)

def sketchfab_models_api(request):
    """API endpoint to get all Sketchfab models"""
    models = SketchfabModel.objects.filter(is_public=True).values(
        'id', 'title', 'description', 'model_uid', 'thumbnail_url'
    )
    return JsonResponse(list(models), safe=False)

def sketchfab_model_detail_api(request, model_id):
    """API endpoint to get specific Sketchfab model details"""
    try:
        model = SketchfabModel.objects.get(id=model_id, is_public=True)
        data = {
            'id': model.id,
            'title': model.title,
            'description': model.description,
            'model_uid': model.model_uid,
            'thumbnail_url': model.thumbnail_url,
            'embed_url': model.get_embed_url()
        }
        return JsonResponse(data)
    except SketchfabModel.DoesNotExist:
        return JsonResponse({'error': 'Model not found'}, status=404)

from .models import GLTFAsset

def chart_animation_view(request):
    try:
        # Fetch the model you want to display
        active_model = GLTFAsset.objects.get(is_active=True)
        print(f"Active model found: {active_model.title}")  # Debug
        print(f"Model file: {active_model.asset_file.url}")  # Debug
    except GLTFAsset.DoesNotExist:
        active_model = None
        print("No active model found")  # Debug

    breadcrumbs = [
            {'name': 'CART ANIMATION', 'path': '#'}
        ]

    context = {
        'active_model': active_model,
        'breadcrumbs': breadcrumbs,
    }
    return render(request, 'ads/computer-graphics.html', context)


import requests

def verify_recaptcha(token):
    secret_key = settings.RECAPTCHA_PRIVATE_KEY
    response = requests.post(
        "https://www.google.com/recaptcha/api/siteverify",
        data={
            "secret": secret_key,
            "response": token
        }
    )
    return response.json().get('success', False)

@csrf_exempt
def your_protected_view(request):
    token = request.POST.get('recaptcha-token')
    if not verify_recaptcha(token):
        return JsonResponse({'status': 'error', 'message': 'reCAPTCHA verification failed'}, status=400)
    # Proceed with your logic

    #protect API endpoints
@require_http_methods(["POST"])
@csrf_exempt
def load_data_api(request):
    token = request.POST.get('recaptcha-token')
    if not verify_recaptcha(token):
        return JsonResponse({'status': 'error', 'message': 'reCAPTCHA verification failed'}, status=400)
    try:
        call_command('load_sample_data', verbosity=0)
        nodes_count = ApplicationLanguage.objects.count()
        links_count = LanguageDependency.objects.count()
        return JsonResponse({
            'status': 'success',
            'message': f'Sample data loaded successfully. {nodes_count} languages and {links_count} dependencies created.',
            'nodes_created': nodes_count,
            'links_created': links_count,
        }, status=200)
    except Exception as e:
        logger.exception("Error running load_sample_data command via API.")
        return JsonResponse({
            'status': 'error',
            'message': f'Failed to load sample data: {str(e)}'
        }, status=500)

def verify_recaptcha(token):
    secret_key = "6LeFHOgrAAAAAJw6gsN0Cu3KKNruYF8dXYNjr080"
    response = requests.post(
        "https://www.google.com/recaptcha/api/siteverify",
        data={
            "secret": secret_key,
            "response": token
        }
    )
    return response.json().get('success', False)





class AdUnfavoriteView(LoginRequiredMixin, View):
    """Removes an Ad from the user's favorites list."""

    def get(self, request, pk):
        ad = get_object_or_404(Ad, pk=pk)

        # Delete the matching Fav record
        Fav.objects.filter(ad=ad, user=request.user).delete()

        # Redirect back to the ad's detail page
        return redirect(ad.get_absolute_url())

class AdFavoriteToggleView(LoginRequiredMixin, View):
    """Toggles the favorite status of an Ad for the current user."""

    def get(self, request, pk):
        ad = get_object_or_404(Ad, pk=pk)
        user = request.user

       # Calculate the fallback URL using reverse() instead of get_absolute_url()
        fallback_url = reverse('ads:ad_detail', kwargs={'slug': ad.slug})

        # Determine where to redirect back to
        # Use fallback_url if 'next' parameter is missing
        redirect_to = request.POST.get('next', request.GET.get('next', fallback_url))

        # Check if the Fav record already exists
        try:
            fav = Fav.objects.get(ad=ad, user=user)
            # If it exists, UN-FAVORITE (delete)
            fav.delete()
        except Fav.DoesNotExist:
            # If it doesn't exist, FAVORITE (create)
            Fav.objects.create(ad=ad, user=user)

        # Redirect back
        return redirect(redirect_to)

class AdFavoriteView(LoginRequiredMixin, TemplateView):
    # This view will handle the action AND render a confirmation page.
    template_name = 'ads/favorite.html'

    def get_context_data(self, **kwargs):
        context = super().get_context_data(**kwargs)

        # 1. Execute the favorite action
        pk = self.kwargs['pk']
        ad = get_object_or_404(Ad, pk=pk)

        # Action: FAVORITE
        Fav.objects.update_or_create(ad=ad, user=self.request.user)

        # 2. Add context for the template
        context['ad'] = ad
        context['action'] = 'added to'
        context['return_url'] = ad.get_absolute_url()

        return context

class AdUnfavoriteView(LoginRequiredMixin, TemplateView):
    # This view will handle the action AND render a confirmation page.
    template_name = 'ads/unfavorite.html'

    def get_context_data(self, **kwargs):
        context = super().get_context_data(**kwargs)

        # 1. Execute the unfavorite action
        pk = self.kwargs['pk']
        ad = get_object_or_404(Ad, pk=pk)

        # Action: UNFAVORITE
        Fav.objects.filter(ad=ad, user=self.request.user).delete()

        # 2. Add context for the template
        context['ad'] = ad
        context['action'] = 'removed from'
        context['return_url'] = ad.get_absolute_url()

        return context

from django.views import View # <-- ADDED
from django.shortcuts import render, redirect # <-- ADDED
from django.http import JsonResponse, HttpResponseBadRequest
from django.core.files.uploadedfile import InMemoryUploadedFile
from django.urls import reverse # <-- ADDED
from django.utils import translation # <-- ADDED
from django.conf import settings # <-- ADDED
from django.utils import timezone # <-- ADDED

import logging

log = logging.getLogger(__name__)


from ads.forms import WebformCaptchaForm # <-- IMPORT THE NEW FORM
from ads.models import WebformSubmission # <-- IMPORT THE MODEL

import random
import string
from django.utils.translation import gettext as _
from django.views.decorators.csrf import csrf_exempt
from django.utils.decorators import method_decorator

logger = logging.getLogger(__name__)

class WebFormView(View):#ads/feedback_form_en.html
    template_map = {
        'en': 'ads/web_form_uk.html',
        'uk': 'ads/web_form_uk.html',
    }

    def get(self, request, *args, **kwargs):
        # Handle language switching
        lang_code = request.GET.get('lang_code')
        if lang_code:
            translation.activate(lang_code)
            request.session[translation.LANGUAGE_SESSION_KEY] = lang_code
            response = redirect(request.GET.get('next', reverse('ads:web_form')))
            return response

        # Get template based on language
        lang = translation.get_language()
        template_name = self.template_map.get(lang, self.template_map['en'])

        # Initialize form
        form = WebformCaptchaForm()

        # Generate CAPTCHA
        from captcha.models import CaptchaStore
        from captcha.helpers import captcha_image_url
        captcha_key = CaptchaStore.generate_key()
        captcha_image_url = captcha_image_url(captcha_key)

        # Generate audio CAPTCHA code
        audio_code = self._generate_audio_captcha(request)

        context = {
            'form': form,
            'captcha_key': captcha_key,
            'captcha_image_url': captcha_image_url,
            'audio_captcha_code': audio_code
        }

        return render(request, template_name, context)

    def post(self, request, *args, **kwargs):
        try:
            form = WebformCaptchaForm(request.POST, request.FILES)

            if form.is_valid():
                # Validate CAPTCHA based on mode
                captcha_mode = request.POST.get('captcha_mode', 'visual')
                validation_error = self._validate_captcha(request, form, captcha_mode)

                if validation_error:
                    return validation_error

                # Save form data
                submission_instance = form.save(commit=False)
                submission_instance.save()

                # Send notifications
                final_message = self._send_notifications(submission_instance)

                # Clear session data
                self._clear_captcha_session(request)

                redirect_url = reverse('ads:web_form_assertion')

                return JsonResponse({
                    'message': final_message,
                    'redirect_url': redirect_url,
                    'status': 'success'
                })

            else:
                return self._handle_form_errors(form, request)

        except Exception as e:
            logger.exception("Unexpected error during form submission")
            return JsonResponse({
                'status': 'error',
                'message': _('An unexpected error occurred. Please try again.')
            }, status=500)

    def _generate_audio_captcha(self, request):
        """Generate audio CAPTCHA code and store in session"""
        audio_code = ''.join(random.choices(string.ascii_uppercase + string.digits, k=6))
        request.session['audio_captcha_code'] = audio_code
        request.session['audio_captcha_generated'] = timezone.now().isoformat()
        return audio_code

    def _validate_captcha(self, request, form, captcha_mode):
        """Validate CAPTCHA based on mode"""
        if captcha_mode == 'audio':
            audio_response = form.cleaned_data.get('audio_captcha_response', '').upper().strip()
            session_code = request.session.get('audio_captcha_code', '')

            # Check if audio response is provided
            if not audio_response:
                return self._get_captcha_error_response(
                    _('Please enter the audio CAPTCHA code.'),
                    'audio_captcha_response'
                )

            # Check if audio response matches session
            if audio_response != session_code:
                return self._get_captcha_error_response(
                    _('Invalid audio CAPTCHA code. Please try again.'),
                    'audio_captcha_response'
                )
        else:
            # Visual CAPTCHA validation - check if there are captcha errors
            if 'captcha' in form.errors:
                return self._get_captcha_error_response(
                    _('Invalid visual CAPTCHA. Please try again.'),
                    'captcha'
                )
        return None

    def _get_captcha_error_response(self, error_message, field_name):
        """Generate error response with new CAPTCHA data"""
        from captcha.models import CaptchaStore
        from captcha.helpers import captcha_image_url

        new_key = CaptchaStore.generate_key()
        new_image_url = captcha_image_url(new_key)
        new_audio_code = self._generate_audio_captcha(self.request)

        return JsonResponse({
            'status': 'error',
            'form_errors': {field_name: [error_message]},
            'message': _('Security check failed.'),
            'new_cptch_key': new_key,
            'new_cptch_image': new_image_url,
            'audio_captcha_code': new_audio_code
        }, status=400)

    def _send_notifications(self, submission_instance):
        """Send email notifications"""
        final_message = _("Your message has been sent successfully!")
        try:
            # WebformSubmissionAdminNotification(submission_instance).send()
            logger.info("Admin notification processed.")
        except Exception as e:
            logger.error(f"Error sending admin notification: {e}")

        try:
            # WebformSubmissionUserConfirmation(submission_instance).send()
            logger.info(f"User confirmation email sent to {submission_instance.email}.")
        except Exception as e:
            logger.warning(f"Error sending user confirmation: {e}")
            final_message = _("Message submitted, but confirmation email failed.")

        return final_message

    def _clear_captcha_session(self, request):
        """Clear CAPTCHA session data"""
        keys = ['audio_captcha_code', 'audio_captcha_generated']
        for key in keys:
            if key in request.session:
                del request.session[key]

    def _handle_form_errors(self, form, request):
        """Handle form validation errors"""
        from captcha.models import CaptchaStore
        from captcha.helpers import captcha_image_url

        new_key = CaptchaStore.generate_key()
        new_image_url = captcha_image_url(new_key)
        new_audio_code = self._generate_audio_captcha(request)

        # Get all error messages
        error_messages = []
        for field, errors in form.errors.items():
            for error in errors:
                error_messages.append(str(error))

        first_error = error_messages[0] if error_messages else _("Please check the form for errors.")

        return JsonResponse({
            'status': 'error',
            'form_errors': form.errors,
            'message': first_error,
            'new_cptch_key': new_key,
            'new_cptch_image': new_image_url,
            'audio_captcha_code': new_audio_code
        }, status=400)


class WebformAssertionView(View):
    """View for successful form submission assertion page"""

    template_map = {
        'en': 'ads/web_form_assertion_en.html',
        'uk': 'ads/web_form_assertion_uk.html',
    }

    def get(self, request, *args, **kwargs):
        lang = translation.get_language()
        template_name = self.template_map.get(lang, self.template_map['en'])

        context = {
            'success_message': _('Your form has been submitted successfully!'),
            'redirect_url': reverse('ads:feedback_form')
        }

        return render(request, template_name, context)


@method_decorator(csrf_exempt, name='dispatch')
class GenerateAudioCaptchaView(View):
    def get(self, request):
        """Generate new audio CAPTCHA code"""
        try:
            audio_code = ''.join(random.choices(string.ascii_uppercase + string.digits, k=6))
            request.session['audio_captcha_code'] = audio_code
            request.session['audio_captcha_generated'] = timezone.now().isoformat()

            return JsonResponse({
                'status': 'success',
                'audio_code': audio_code,
                'message': _("New audio code generated")
            })
        except Exception as e:
            logger.error(f"Error generating audio CAPTCHA: {e}")
            return JsonResponse({
                'status': 'error',
                'message': _('Failed to generate audio code')
            }, status=500)


def generate_audio_captcha(request):
    """Generate a new audio CAPTCHA code"""
    try:
        audio_code = ''.join(random.choices(string.ascii_uppercase + string.digits, k=6))
        request.session['audio_captcha_code'] = audio_code
        request.session['audio_captcha_generated'] = timezone.now().isoformat()

        return JsonResponse({
            'status': 'success',
            'audio_code': audio_code,
            'message': _("Audio CAPTCHA code generated successfully")
        })
    except Exception as e:
        logger.error(f"Error generating audio CAPTCHA: {e}")
        return JsonResponse({
            'status': 'error',
            'message': _('Failed to generate audio CAPTCHA')
        }, status=500)


def text_to_speech(request):
    """Convert text to speech using Web Speech API"""
    text = request.GET.get('text', '')

    if not text:
        return JsonResponse({'error': 'No text provided'}, status=400)

    # For security, validate that the text matches the session audio CAPTCHA
    session_code = request.session.get('audio_captcha_code', '')

    # Clean the text - remove spaces and convert to uppercase for comparison
    cleaned_text = text.replace(' ', '').upper()

    if cleaned_text != session_code:
        return JsonResponse({
            'error': 'Invalid CAPTCHA code',
            'message': _('Security validation failed')
        }, status=403)

    # Return the text for client-side speech synthesis
    return JsonResponse({
        'status': 'success',
        'text': text,
        'message': _('Text ready for speech synthesis')
    })

"""
class WebformAssertionView(TemplateView):
    def get(self, request, *args, **kwargs):
        # Check if a language change has been requested in the URL
        lang_code = request.GET.get('lang_code')
        if lang_code:
            translation.activate(lang_code)
            request.session[translation.LANGUAGE_SESSION_KEY] = lang_code
            response = redirect(request.GET.get('next', '/'))  # Redirect after language change
            return response

        # Get the current language from the request
        lang = translation.get_language()

        # Choose the correct template based on the active language
        if lang == 'en':
            template_name = 'ads/web_form_assertion_en.html'
        else:
            template_name = 'ads/web_form_assertion_uk.html'

        # Render the correct template
        return render(request, template_name)
"""

class AjaxTableDashboardView(TemplateView):
    template_name = 'ads/ajax_table_interface.html'

    def get_context_data(self, **kwargs):
        context = super().get_context_data(**kwargs)

        # Define table configurations with fallbacks
        table_configs = {
            'language': {'title': 'Application Language', 'api_url': '/ajax/table-language-data/'},
            'dependency': {'title': 'Language Dependency', 'api_url': '/ajax/table-dependency-data/'},
            'application': {'title': 'Application', 'api_url': '/ajax/table-application-data/'},
            'sketchfab': {'title': 'Sketchfab Model', 'api_url': '/ajax/table-sketchfab-data/'},
            'ad': {'title': 'Ad', 'api_url': '/ajax/table-ad-data/'},
            'comment': {'title': 'Comment', 'api_url': '/ajax/table-comment-data/'},
            'order': {'title': 'Order', 'api_url': '/ajax/table-order-data/'},
            'orderitem': {'title': 'Order Item', 'api_url': '/ajax/table-orderitem-data/'},
            'category': {'title': 'Category', 'api_url': '/ajax/table-category-data/'},
            'popularity': {'title': 'Popularity', 'api_url': '/ajax/table-popularity-data/'},
            #'enhanced_language': {'title': 'Enhanced Language', 'api_url': '/ajax/table-enhanced-language-data/'},
        }

        # Try to use URL names, fallback to absolute URLs
        from django.urls import reverse, NoReverseMatch
        final_table_classes = {}

        for key, config in table_configs.items():
            url_name = f"ajax_table_{key}_data_api"
            try:
                # Try to use the URL name
                api_url = reverse(url_name)
                final_table_classes[key] = {
                    'title': config['title'],
                    'api_url': api_url,
                    'type': 'ajax'
                }
            except NoReverseMatch:
                # Fallback to absolute URL
                final_table_classes[key] = {
                    'title': config['title'],
                    'api_url': config['api_url'],
                    'type': 'ajax_absolute'
                }

        context['table_classes'] = final_table_classes
        return context
'''
def ajax_table_dashboard(request):
    table_classes = {
        'language': {'title': 'Application Languages'},
        'dependency': {'title': 'Language Dependencies'},
        'application': {'title': 'Applications'},
        'sketchfab': {'title': 'Sketchfab Models'},
        'ad': {'title': 'Ads'},
        'comment': {'title': 'Comments'},
        'order': {'title': 'Orders'},
        'orderitem': {'title': 'Order Items'},
        'category': {'title': 'Categories'},
        'popularity': {'title': 'Popularity'},
        'enhanced_language': {'title': 'Enhanced Languages'},  # ADD THIS
    }
    return render(request, 'ads/ajax_table_interface.html', {'table_classes': table_classes})
'''

from django.views import View
from django.http import JsonResponse

class AjaxTableLanguageDataAPIView(View):
    def get(self, request, *args, **kwargs):
        # Your logic to fetch and format data for the table
        data = {'data': []}
        return JsonResponse(data)

# ads/views.py - Add this temporary debug view
from django.http import JsonResponse
from django.urls import reverse, NoReverseMatch

def debug_urls(request):
    """Debug view to check all URL patterns"""
    url_patterns = [
        'ajax_table_language_data_api',
        'ajax_table_dependency_data_api',
        'ajax_table_application_data_api',
        'ajax_table_sketchfab_data_api',
        'ajax_table_ad_data_api',
        'ajax_table_comment_data_api',
        'ajax_table_order_data_api',
        'ajax_table_orderitem_data_api',
        'ajax_table_category_data_api',
        'ajax_table_popularity_data_api',
        'ajax_table_enhanced_language_data_api',
    ]

    results = {}
    for pattern in url_patterns:
        try:
            results[pattern] = reverse(pattern)
        except NoReverseMatch as e:
            results[pattern] = f"ERROR: {str(e)}"

    return JsonResponse(results)




from django_tables2 import SingleTableView, RequestConfig
from .tables import (
    ApplicationLanguageTable, LanguageDependencyTable, ApplicationTable,
    SketchfabModelTable, AdTable, CommentTable, OrderTable, OrderItemTable,
    CategoryTable, PopularityTable, EnhancedApplicationLanguageTable
)
from django.http import JsonResponse
from django.shortcuts import render # <--- ADD THIS IMPORT
from django.views.decorators.csrf import csrf_exempt
import json
import logging

# ADD ALL MODEL IMPORTS HERE
from .models import (
    ApplicationLanguage, LanguageDependency, Application,
    SketchfabModel, Ad, Comment, Order, OrderItem,
    Category, Popularity
)


logger = logging.getLogger(__name__)

# Dashboard view
class TableDashboardView(SingleTableView):
    template_name = 'ads/table_interface.html'
    model = ApplicationLanguage
    table_class = ApplicationLanguageTable
    paginate_by = 10

    def get_context_data(self, **kwargs):
        context = super().get_context_data(**kwargs)
        # Add all table classes to context for reference
        context['table_classes'] = {
            'language': {'title': 'Application Language', 'api_url_name': 'table_language_data_api'},
            'dependency': {'title': 'Language Dependency', 'api_url_name': 'table_dependency_data_api'},
            'application': {'title': 'Application', 'api_url_name': 'table_application_data_api'},
            'sketchfab': {'title': 'Sketchfab Model', 'api_url_name': 'table_sketchfab_data_api'},
            'ad': {'title': 'Ad', 'api_url_name': 'table_ad_data_api'},
            'comment': {'title': 'Comment', 'api_url_name': 'table_comment_data_api'},
            'order': {'title': 'Order', 'api_url_name': 'table_order_data_api'},
            'orderitem': {'title': 'Order Item', 'api_url_name': 'table_orderitem_data_api'},
            'category': {'title': 'Category', 'api_url_name': 'table_category_data_api'},
            'popularity': {'title': 'Popularity', 'api_url_name': 'table_popularity_data_api'},
            #'enhanced_language': {'title': 'Enhanced Language', 'api_url_name': 'table_enhanced_language_data_api'},

        }
        return context


# AJAX API endpoints for each table
def build_table_data(table):
    table_data = []
    for row in table.rows:
        row_data = {}
        for column in table.columns:
            cell_value = row.get_cell(column.name)
            if cell_value is None:
                cell_value = ""
            row_data[column.name] = str(cell_value)
        table_data.append(row_data)
    return table_data

# ads/views.py - Corrected API endpoints
from django.http import JsonResponse
from django.views.decorators.csrf import csrf_exempt
from django_tables2 import RequestConfig
import logging

logger = logging.getLogger(__name__)

def safe_serialize_value(value):
    """Safely serialize any value for JSON response"""
    if hasattr(value, 'strftime'):
        # Handle datetime objects
        return value.strftime('%Y-%m-%d %H:%M')
    elif hasattr(value, '__str__'):
        # Handle model instances and other objects
        return str(value)
    else:
        return value

@csrf_exempt
def table_language_data_api(request):
    """API for Application Language Table"""
    try:
        queryset = ApplicationLanguage.objects.all().order_by('-application_count')
        table = ApplicationLanguageTable(queryset)
        RequestConfig(request, paginate={'per_page': 10}).configure(table)

        # Convert table to JSON-serializable format
        table_data = []
        for row in table.rows:
            row_data = {}
            for column, cell in row.items():  # Fixed: column is BoundColumn, cell is value
                row_data[column.name] = safe_serialize_value(cell)  # Use column.name as key
            table_data.append(row_data)

        return JsonResponse({
            'data': table_data,
            'total_count': queryset.count(),
            'columns': [column.verbose_name for column in table.columns]
        })
    except Exception as e:
        logger.exception("Error in language table API")
        return JsonResponse({'error': str(e)}, status=500)

@csrf_exempt
def table_dependency_data_api(request):
    """API for Language Dependency Table"""
    try:
        queryset = LanguageDependency.objects.all().select_related('source_language', 'target_language')
        table = LanguageDependencyTable(queryset)
        RequestConfig(request, paginate={'per_page': 10}).configure(table)

        table_data = []
        for row in table.rows:
            row_data = {}
            for column, cell in row.items():  # Fixed
                row_data[column.name] = safe_serialize_value(cell)
            table_data.append(row_data)

        return JsonResponse({
            'data': table_data,
            'total_count': queryset.count()
        })
    except Exception as e:
        logger.exception("Error in dependency table API")
        return JsonResponse({'error': str(e)}, status=500)

@csrf_exempt
def table_application_data_api(request):
    """API for Application Table"""
    try:
        queryset = Application.objects.all().select_related('primary_language')
        table = ApplicationTable(queryset)
        RequestConfig(request, paginate={'per_page': 10}).configure(table)

        table_data = []
        for row in table.rows:
            row_data = {}
            for column, cell in row.items():  # Fixed
                row_data[column.name] = safe_serialize_value(cell)
            table_data.append(row_data)

        return JsonResponse({
            'data': table_data,
            'total_count': queryset.count()
        })
    except Exception as e:
        logger.exception("Error in application table API")
        return JsonResponse({'error': str(e)}, status=500)
'''
@csrf_exempt
def table_sketchfab_data_api(request):
    """API for Sketchfab Model Table"""
    try:
        queryset = SketchfabModel.objects.filter(is_public=True)
        table = SketchfabModelTable(queryset)
        RequestConfig(request, paginate={'per_page': 10}).configure(table)

        table_data = []
        for row in table.rows:
            row_data = {}
            for column, cell in row.items():  # Fixed
                row_data[column.name] = safe_serialize_value(cell)
            table_data.append(row_data)

        return JsonResponse({
            'data': table_data,
            'total_count': queryset.count()
        })
    except Exception as e:
        logger.exception("Error in sketchfab table API")
        return JsonResponse({'error': str(e)}, status=500)
'''
@csrf_exempt
def table_sketchfab_data_api(request):
    """API for Sketchfab Model Table - Bypassing django-tables2 for template columns"""
    try:
        queryset = SketchfabModel.objects.filter(is_public=True).order_by('-created_at')[:10]

        table_data = []
        for model in queryset:

            # --- PREVIEW HTML STRING ---
            # Uses data-uid for JS to build an IFRAME modal (best practice for in-page preview)
            preview_html = (
                f'<button class="btn btn-sm btn-outline-primary preview-3d" '
                f'data-uid="{model.model_uid}">3D Preview</button>'
            )

            # --- EMBED HTML STRING ---
            # Uses the new get_model_page_url for external viewing
            external_url = model.get_model_page_url()
            embed_html = (
                f'<a href="{external_url}" target="_blank" class="btn btn-sm btn-outline-info">'
                f'Open in Sketchfab</a>'
            )

            # Formatting other fields
            is_public_badge = '<span class="badge bg-success">Yes</span>' if model.is_public else '<span class="badge bg-danger">No</span>'
            created_at_display = model.created_at.strftime('%Y-%m-%d %H:%M') if model.created_at else "N/A"
            description_short = str(model.description)[:50] + '...' if model.description and len(model.description) > 50 else str(model.description)

            row_data = {
                'title': model.title,
                'description': description_short,
                'is_public': is_public_badge,
                'created_at': created_at_display,
                'preview': preview_html, # Now functional
                'embed': embed_html,     # Now functional
            }
            table_data.append(row_data)

        # Include column names for the AJAX frontend to build headers correctly
        columns = ['title', 'description', 'is_public', 'created_at', 'preview', 'embed']

        return JsonResponse({
            'data': table_data,
            'total_count': SketchfabModel.objects.filter(is_public=True).count(),
            'columns': columns
        })
    except Exception as e:
        logger.exception("Error in sketchfab table API (Fixed)")
        return JsonResponse({'error': str(e)}, status=500)

@csrf_exempt
def table_ad_data_api(request):
    """Simple API for Ad Table - bypass django-tables2"""
    try:
        ads = Ad.objects.all()[:10]  # Get first 10 ads

        table_data = []
        for ad in ads:
            # Build status badges safely without backslashes in f-strings
            available_badge = '<span class="badge bg-success">Available</span>' if ad.is_available else '<span class="badge bg-secondary">Unavailable</span>'
            featured_badge = '<span class="badge bg-warning">Featured</span>' if ad.is_featured else ''

            row_data = {
                'title': ad.title,
                'price_display': f"${ad.price:.2f}" if ad.price else "N/A",
                'app_type': ad.get_app_type_display() if ad.app_type else "N/A",
                'app_name': ad.get_app_name_display() if ad.app_name else "N/A",
                'status_badge': f'{available_badge} {featured_badge}',
                'created_at': ad.created_at.strftime('%Y-%m-%d %H:%M') if ad.created_at else "N/A"
            }
            table_data.append(row_data)

        return JsonResponse({
            'data': table_data,
            'total_count': Ad.objects.count()
        })
    except Exception as e:
        logger.exception("Error in ad table API")
        return JsonResponse({'error': str(e)}, status=500)



@csrf_exempt
def table_comment_data_api(request):
    """API for Comment Table"""
    try:
        queryset = Comment.objects.all().select_related('owner', 'ad')
        table = CommentTable(queryset)
        RequestConfig(request, paginate={'per_page': 10}).configure(table)

        table_data = []
        for row in table.rows:
            row_data = {}
            for column, cell in row.items():  # Fixed
                row_data[column.name] = safe_serialize_value(cell)
            table_data.append(row_data)

        return JsonResponse({
            'data': table_data,
            'total_count': queryset.count()
        })
    except Exception as e:
        logger.exception("Error in comment table API")
        return JsonResponse({'error': str(e)}, status=500)

@csrf_exempt
def table_order_data_api(request):
    """API for Order Table"""
    try:
        queryset = Order.objects.all().select_related('user')
        table = OrderTable(queryset)
        RequestConfig(request, paginate={'per_page': 10}).configure(table)

        table_data = []
        for row in table.rows:
            row_data = {}
            for column, cell in row.items():  # Fixed
                row_data[column.name] = safe_serialize_value(cell)
            table_data.append(row_data)

        return JsonResponse({
            'data': table_data,
            'total_count': queryset.count()
        })
    except Exception as e:
        logger.exception("Error in order table API")
        return JsonResponse({'error': str(e)}, status=500)

@csrf_exempt
def table_orderitem_data_api(request):
    """API for Order Item Table"""
    try:
        queryset = OrderItem.objects.all().select_related('order')
        table = OrderItemTable(queryset)
        RequestConfig(request, paginate={'per_page': 10}).configure(table)

        table_data = []
        for row in table.rows:
            row_data = {}
            for column, cell in row.items():  # Fixed
                row_data[column.name] = safe_serialize_value(cell)
            table_data.append(row_data)

        return JsonResponse({
            'data': table_data,
            'total_count': queryset.count()
        })
    except Exception as e:
        logger.exception("Error in orderitem table API")
        return JsonResponse({'error': str(e)}, status=500)

@csrf_exempt
def table_category_data_api(request):
    """API for Category Table"""
    try:
        queryset = Category.objects.all()
        table = CategoryTable(queryset)
        RequestConfig(request, paginate={'per_page': 10}).configure(table)

        table_data = []
        for row in table.rows:
            row_data = {}
            for column, cell in row.items():  # Fixed
                row_data[column.name] = safe_serialize_value(cell)
            table_data.append(row_data)

        return JsonResponse({
            'data': table_data,
            'total_count': queryset.count()
        })
    except Exception as e:
        logger.exception("Error in category table API")
        return JsonResponse({'error': str(e)}, status=500)

@csrf_exempt
def table_popularity_data_api(request):
    """API for Popularity Table"""
    try:
        queryset = Popularity.objects.all()
        table = PopularityTable(queryset)
        RequestConfig(request, paginate={'per_page': 10}).configure(table)

        table_data = []
        for row in table.rows:
            row_data = {}
            for column, cell in row.items():  # Fixed
                row_data[column.name] = safe_serialize_value(cell)
            table_data.append(row_data)

        return JsonResponse({
            'data': table_data,
            'total_count': queryset.count()
        })
    except Exception as e:
        logger.exception("Error in popularity table API")
        return JsonResponse({'error': str(e)}, status=500)

@csrf_exempt
def table_enhanced_language_data_api(request):
    """API for Enhanced 3D Language Table"""
    try:
        queryset = ApplicationLanguage.objects.all().order_by('-application_count')
        table = EnhancedApplicationLanguageTable(queryset)
        RequestConfig(request, paginate={'per_page': 10}).configure(table)

        table_data = []
        for row in table.rows:
            row_data = {}
            for column, cell in row.items():  # Fixed
                row_data[column.name] = safe_serialize_value(cell)
            table_data.append(row_data)

        return JsonResponse({
            'data': table_data,
            'total_count': queryset.count()
        })
    except Exception as e:
        logger.exception("Error in enhanced language table API")
        return JsonResponse({'error': str(e)}, status=500)


def test_ad_list(request):
    # A simple, straightforward view
    ads = Ad.objects.all()[:5]  # Get just 5 ads
    context = {'ads': ads}
    return render(request, 'ads/test_ad_list.html', context)





# Create a formset for AdImage
# The formset will handle multiple image uploads for a single Ad instance
AdImageFormSet = inlineformset_factory(
    Ad,
    AdImage,
    fields=('image', 'order'),
    extra=4,
    can_delete=True
)

def handle_language_change(request):
    # Your custom logic for language handling and redirection
    # For example, you might check a query parameter or session variable
    # and then redirect to the appropriate page.
    # This is just an example, as the function's purpose is not fully known.
    # If no language change is needed, it should return None or a neutral response.
    return None


def set_language(request, lang_code):
    # Activate the selected language
    translation.activate(lang_code)

    # Store the selected language in the session
    request.session[settings.LANGUAGE_SESSION_KEY] = lang_code

    # Set a language cookie if needed
    response = HttpResponseRedirect(request.GET.get('next', '/'))  # Redirect to 'next' or home page
    response.set_cookie(settings.LANGUAGE_COOKIE_NAME, lang_code)  # Save language in cookie

    return response


class AdListView(OwnerListView):
    model = Ad
    template_name = "ads/ad_list.html"

    def get(self, request): # Removed page_number parameter as it's now a GET parameter
        # Correctly indented code block for the get method

        # Trigger the traffic logic right inside the view (skips your IP if matched)
        log_visitor_traffic(request)
        # Calculate statistics counts
        total_hits = VisitorLog.objects.count()
        unique_visitors = VisitorLog.objects.values('ip_address').distinct().count()

# ─── ADDED FOR IFRAME MULTILINGUAL SWITCHING ────────────────────────
        # 1. Look for '?lang=uk' or '?lang=en' coming from the iframe wrapper
        user_lang = request.GET.get('lang')

        # 2. If present and valid, intercept the request and switch Django's language context
        if user_lang in ['en', 'uk']:
            translation.activate(user_lang)
            if hasattr(request, 'session'):
                request.session[settings.LANGUAGE_SESSION_KEY] = user_lang
        # ───────────────────────────────────────────────────────────────────

        page_number = request.GET.get('page', 1)
        strval = request.GET.get("search", False)

        if strval:
            query = Q(title__icontains=strval)
            query.add(Q(text__icontains=strval), Q.OR)
            #ad_list = Ad.objects.filter(query).select_related().distinct().order_by('-updated_at')[:81]
            ad_list = Ad.objects.all().order_by('-updated_at').prefetch_related('images')[:81]
            #ad_list = Ad.objects.filter(query).order_by('-updated_at').prefetch_related('images')[:81]
        else:
            #ad_list = Ad.objects.all().order_by('-updated_at')[:81]
            ad_list = Ad.objects.all().order_by('-updated_at').prefetch_related('images')[:81]

        paginator = Paginator(ad_list, 9)  # Show 6 ads per page
        page_obj = paginator.get_page(page_number)

        # Augment ad_list with human-readable time
        for obj in page_obj:
            obj.natural_updated = naturaltime(obj.updated_at)

                # Add lang_code to pagination links so the language persists across pages
      #  for i in range(len(page_obj.paginator.page_range)):
      #      page_obj.paginator.page(i + 1).query_string = f'lang_code={request.LANGUAGE_CODE}'


        ctx = {'page_obj': page_obj,
        'search': strval,
        'current_language': request.LANGUAGE_CODE,
        'total_hits': total_hits,
        'unique_visitors': unique_visitors,
        }

       # Update pagination links with language code and search term
    #    base_url = f'?search={strval}&lang_code={request.LANGUAGE_CODE}'
    #    ctx['pagination_links'] = [
    #        f'{base_url}&page={page}' for page in page_obj.paginator.page_range
    #    ]


        return render(request, self.template_name, ctx)



@login_required
def ad_create(request):
    """
    Function-based view to handle Ad creation with multiple image and video uploads.
    """
    if request.method == 'POST':
        form = CreateForm(request.POST, request.FILES)
        formset = AdImageFormSet(request.POST, request.FILES) #img added

        if form.is_valid() and formset.is_valid():
            # Get the ad instance from the form but don't commit it to the database yet.
            ad = form.save(commit=False)

            # Set the owner to the current logged-in user.
            ad.owner = request.user

            # Step 3: Now, save the ad to the database. This will assign the primary key.
            ad.save()

            # Step 4: Now that the ad has a primary key, save related ManyToMany fields
            # and other related models (like AdImage and AdVideo).
            # The form's custom save logic should handle this.
            #form.save(commit=True)

            # Step 4: Now that the Ad has a PK, save any ManyToMany relationships.
            form.save_m2m() # This handles tags and other many-to-many fields

           # Now, save the formset to link the images to the newly created Ad
            formset.instance = ad
            formset.save()

            # Step 5: Add your custom logic for images and videos here, now that 'ad' has a PK.
            # You can access cleaned data from the form.
            video_file = form.cleaned_data.get('video_file')
            video_url = form.cleaned_data.get('video_url')

            if video_file:
                AdVideo.objects.create(ad=ad, video_file=video_file)
            if video_url:
                AdVideo.objects.create(ad=ad, video_url=video_url)

            # This logic also depends on your forms.py. If your form's save method
            # handles all this, you can just use `form.save()` after setting the owner.
            # But based on the error, this seems to be the issue.

            return redirect('ads:ad_detail', slug=ad.slug)
    else:
        form = CreateForm()
        # No 'instance' is provided here, so it creates a formset with 'extra' blank forms.
        formset = AdImageFormSet(queryset=AdImage.objects.none())

    context = {
        'form': form,
        'formset': formset
    }

    return render(request, 'ads/ad_form.html', context)


@login_required
def ad_update(request, slug):
    """
    Function-based view to handle Ad updates, including new images and videos.
    """
    ad = get_object_or_404(Ad, slug=slug, owner=request.user)

    # Pre-populate the form with existing data, including the video info
    initial_data = {}
    if ad.videos.exists():
        video = ad.videos.first()
        if video.video_url:
            initial_data['video_url'] = video.video_url
        # video_file cannot be pre-populated on the form for security reasons,
        # so we'll handle it during the update logic.


    if request.method == 'POST':
        form = CreateForm(request.POST, request.FILES, instance=ad)
        formset = AdImageFormSet(request.POST, request.FILES, instance=ad)
        if form.is_valid() and formset.is_valid():
            ad = form.save() # commit=True Call form.save() and get the updated ad instance
            formset.save() # This handles saving, updating, and deleting images


            # Handle video uploads/URLs
            video_file = form.cleaned_data.get('video_file')
            video_url = form.cleaned_data.get('video_url')

            # Delete existing videos
            #ad.videos.all().delete() #video-01-extra

            if video_file or video_url:
                AdVideo.objects.create(
                    ad=ad,
                    video_file=video_file,
                    video_url=video_url
                )

            # Re-save the ad to update the 'updated_at' field
            # This makes the ad go to the top of the list
            #ad.save() #video-02-extra

            return redirect('ads:ad_detail', slug=ad.slug)
    else:
        form = CreateForm(instance=ad)
        formset = AdImageFormSet(instance=ad)

    # Get existing media for the context
    context = {
        'form': form,
        'formset': formset,
        'ad': ad, # Pass the ad instance to the template
        #'ad_images': AdImage.objects.filter(ad=ad).order_by('order'),
        'ad_videos': AdVideo.objects.filter(ad=ad).order_by('order'),
    }
    return render(request, 'ads/ad_form.html', context)

# Assuming you use a single view for both actions (Favorite/Unfavorite)
#@login_required
#def ad_favorite_toggle(request, pk):
#    ad = get_object_or_404(Ad, pk=pk)

    # We will use the 'next' parameter to redirect back to the page the user came from
#    redirect_to = request.POST.get('next', request.GET.get('next', ad.get_absolute_url()))

    # Check if the Fav record already exists
#    try:
#        fav = Fav.objects.get(ad=ad, user=request.user)
        # If it exists, the user wants to UN-FAVORITE it (toggle OFF)
#        fav.delete()
#    except Fav.DoesNotExist:
        # If it doesn't exist, the user wants to FAVORITE it (toggle ON)
#        Fav.objects.create(ad=ad, user=request.user)

    # Redirect back to the ad detail page or wherever the user came from
#    return redirect(redirect_to)

#@login_required
#def ad_favorite(request, pk):
#    ad = get_object_or_404(Ad, pk=pk)
    # Use update_or_create to ensure no duplicates
#    Fav.objects.update_or_create(ad=ad, user=request.user)
#    return redirect(ad.get_absolute_url())

#@login_required
#def ad_unfavorite(request, pk):
#    ad = get_object_or_404(Ad, pk=pk)
#    Fav.objects.filter(ad=ad, user=request.user).delete()
#    return redirect(ad.get_absolute_url())


class AdBrowseView(FilterView):
    model = Ad
    template_name = 'ads/browse.html'  # Use a new template for the browse page
    filterset_class = AdFilter
    context_object_name = 'ad_list'

    def get_context_data(self, **kwargs):
        context = super().get_context_data(**kwargs)

        # Use the unfiltered queryset to get counts for all options
        all_ads = Ad.objects.all()

        # Calculate counts for app_type
        app_type_counts = all_ads.values('app_type').annotate(count=Count('app_type'))
        app_type_dict = {item['app_type']: item['count'] for item in app_type_counts}

        # Calculate counts for app_name
        app_name_counts = all_ads.values('app_name').annotate(count=Count('app_name'))
        app_name_dict = {item['app_name']: item['count'] for item in app_name_counts}

        # --- NEW: Calculate counts for Status/Features (Boolean fields) ---
        feature_counts = {
            'is_available': all_ads.filter(is_available=True).count(),
            'is_featured': all_ads.filter(is_featured=True).count(),
            'api_available': all_ads.filter(api_available=True).count(),
            'has_demo': all_ads.filter(has_demo=True).count(),
        }

                # --- NEW: Calculate counts for Product Type (status) ---
        status_counts = all_ads.values('status').annotate(count=Count('status'))
        status_dict = {item['status']: item['count'] for item in status_counts}

        # --- NEW: Calculate counts for Installation Complexity ---
        complexity_counts = all_ads.values('installation_complexity').annotate(count=Count('installation_complexity'))
        complexity_dict = {item['installation_complexity']: item['count'] for item in complexity_counts}

        # --- NEW: Calculate counts for Licensing ---
        licensing_counts = all_ads.values('licensing_model').annotate(count=Count('licensing_model'))
        licensing_dict = {item['licensing_model']: item['count'] for item in licensing_counts}

        # --- NEW: Calculate counts for Size/License Tier (assuming field name is 'size_opitons') ---
        size_tier_counts = all_ads.values('size_options').annotate(count=Count('size_options'))
        size_tier_dict = {item['size_options']: item['count'] for item in size_tier_counts}

        # --- NEW: Calculate counts for Target Industry ---
        target_industry_counts = all_ads.values('industry_verticals').annotate(count=Count('industry_verticals'))
        industry_dict = {item['industry_verticals']: item['count'] for item in target_industry_counts}

        # --- NEW: Calculate counts for Deployment ---
        deployment_counts = all_ads.values('deployment_type').annotate(count=Count('deployment_type'))
        deployment_dict = {item['deployment_type']: item['count'] for item in deployment_counts}


        # Add the dictionaries to the context
        context['app_type_counts'] = app_type_dict
        context['app_name_counts'] = app_name_dict
        context['feature_counts'] = feature_counts
        context['status_counts'] = status_dict
        context['complexity_counts'] = complexity_dict
        context['licensing_counts'] = licensing_dict
        context['size_tier_counts'] = size_tier_dict
        context['target_industry_counts'] = industry_dict
        context['deployment_counts'] = deployment_dict

        return context

            # translation
    def get(self, request, *args, **kwargs):
        # Check if a language change has been requested in the URL
        lang_code = request.GET.get('lang_code')
        if lang_code:
            translation.activate(lang_code)
            request.session[translation.LANGUAGE_SESSION_KEY] = lang_code
            response = redirect(request.GET.get('next', '/'))  # Redirect after language change
            return response

        # Get the current language from the request
        lang = translation.get_language()

        # Optionally, use different templates for different languages
        #if lang == 'en':
        #    self.template_name = 'ads/ad_detail_en.html'
        #else:
        #    self.template_name = 'ads/ad_detail_uk.html'

        if lang == 'en':
            self.template_name = 'ads/browse_en.html'
        elif lang == 'uk':
            self.template_name = 'ads/browse_uk.html'
        elif lang == 'es':
            self.template_name = 'ads/browse_es.html'
        elif lang == 'pt':
            self.template_name = 'ads/browse_pt.html'
        elif lang == 'de':
            self.template_name = 'ads/browse_de.html'
        elif lang == 'ar':
            self.template_name = 'ads/browse_ar.html'
        else:
            self.template_name = 'ads/browse_en.html'

        return super().get(request, *args, **kwargs)
        #return render(request, template_name)


    # Remove the get_queryset method.
    # The FilterView base class handles this automatically.

    #    def get_queryset(self):
        # This will get the queryset from the filter and apply the search.
     #   queryset = super().get_queryset()
        #return queryset.order_by('-updated_at')
     #   return queryset


class AdDetailView(OwnerDetailView):
    model = Ad
    template_name = 'ads/ad_detail.html'
    context_object_name = 'ad'
    # Use a slug for the URL lookup instead of a primary key
    slug_field = 'slug'
    slug_url_kwarg = 'slug'

    # translation
    def get(self, request, *args, **kwargs):
        # Check if a language change has been requested in the URL
        lang_code = request.GET.get('lang_code')
        if lang_code:
            translation.activate(lang_code)
            request.session[translation.LANGUAGE_SESSION_KEY] = lang_code
            response = redirect(request.GET.get('next', '/'))  # Redirect after language change
            return response

        # Get the current language from the request
        lang = translation.get_language()

        # Optionally, use different templates for different languages
        #if lang == 'en':
        #    self.template_name = 'ads/ad_detail_en.html'
        #else:
        #    self.template_name = 'ads/ad_detail_uk.html'

        if lang == 'en':
            self.template_name = 'ads/ad_detail_en.html'
        elif lang == 'uk':
            self.template_name = 'ads/ad_detail_uk.html'
        elif lang == 'es':
            self.template_name = 'ads/ad_detail_es.html'
        elif lang == 'pt':
            self.template_name = 'ads/ad_detail_pt.html'
        elif lang == 'de':
            self.template_name = 'ads/ad_detail_de.html'
        elif lang == 'ar':
            self.template_name = 'ads/ad_detail_ar.html'
        else:
            self.template_name = 'ads/ad_detail_en.html'

        return super().get(request, *args, **kwargs)

    def get_context_data(self, **kwargs):
        context = super().get_context_data(**kwargs)
        ad = self.object  # The current ad object

        user = self.request.user # add for favourites

        # Retrieve all ads ordered by their creation date
        all_ads = Ad.objects.order_by('-created_at')

        # Find the index of the current ad in the ordered list
        try:
            current_ad_index = list(all_ads).index(ad)
        except ValueError:
            current_ad_index = -1 # Handle case where ad is not in list

        # Determine the previous and next ads based on the index
        previous_ad = None
        if current_ad_index > 0:
            previous_ad = all_ads[current_ad_index - 1]

        next_ad = None
        if current_ad_index < len(all_ads) - 1:
            next_ad = all_ads[current_ad_index + 1]

        # Add the objects to the context
        context['previous_ad'] = previous_ad
        context['next_ad'] = next_ad

        context['comments'] = ad.comment_set.all() # Use the reverse relationship manager
        context['comment_form'] = CommentForm()
        context['tags'] = ad.tags.all()
        context['ad_videos'] = ad.videos.all() # Use the reverse relationship manager

        context['is_ad_favorite'] = False
        if user.is_authenticated:
            # Check for the existence of a Fav record for this ad and user
            # IMPORTANT: The filter should be inside the 'if' block to use the authenticated user
            context['is_ad_favorite'] = Fav.objects.filter(ad=ad, user=user).exists()

        return context



# The AdCreateView post method can be simplified to use form_valid
class AdCreateView(OwnerCreateView):
    model = Ad
    form_class = CreateForm
    template_name = 'ads/ad_form.html'
    success_url = reverse_lazy('ads:all')

    def form_valid(self, form):
        ad = form.save(commit=False)
        ad.owner = self.request.user
        ad.save()
        form.save_m2m()
        return redirect(self.success_url)

class AdUpdateView(OwnerUpdateView):
    model = Ad
    form_class = CreateForm
    template_name = 'ads/ad_form.html'
    success_url = reverse_lazy('ads:all')
    # Set the slug field for the view
    slug_field = 'slug'
    slug_url_kwarg = 'slug'

    def get_object(self, queryset=None):
        # Use get_object to handle a user trying to update someone else's ad
        slug = self.kwargs.get(self.slug_url_kwarg)
        return get_object_or_404(Ad, slug=slug, owner=self.request.user)

class AdDeleteView(OwnerDeleteView):
    model = Ad
    success_url = reverse_lazy('ads:all')
    # Set the slug field for the view
    slug_field = 'slug'
    slug_url_kwarg = 'slug'

# This function is redundant, as AdListView handles it
# def ad_list(request):
#     ad_list = Ad.objects.all()
#     paginator = Paginator(ad_list, 3)
#     page_number = request.GET.get('page')
#     page_obj = paginator.get_page(page_number)
#     return render(request, 'ads/ad_list.html', {'page_obj': page_obj})

def stream_file(request, slug):
    """
    View to stream a picture file associated with an Ad.
    """
    ad = get_object_or_404(Ad, slug=slug)

    if ad.picture:
        response = HttpResponse(ad.picture, content_type=ad.content_type)
        response['Content-Length'] = len(ad.picture)
        return response

    return HttpResponse("Picture not found.", status=404)

def stream_image(request, slug, pk):
    """
    View to stream an image file associated with an Ad.
    """
    ad_image = get_object_or_404(AdImage, ad__slug=slug, pk=pk)

    if ad_image.image:
        file_path = ad_image.image.path
        # Use FileWrapper to efficiently stream large files
        wrapper = FileWrapper(open(file_path, 'rb'))
        response = HttpResponse(wrapper, content_type='image/jpeg') # or other image type
        response['Content-Length'] = ad_image.image.size
        response['Content-Disposition'] = f'inline; filename="{ad_image.image.name.split("/")[-1]}"'
        return response

    return HttpResponse("Image not found.", status=404)

'''
def stream_file(request, slug):
    # Change from pk to slug
    ad = get_object_or_404(Ad, slug=slug)
    response = HttpResponse()
    response['Content-Type'] = ad.content_type
    response['Content-Length'] = len(ad.picture)
    response.write(ad.picture)
    return response
'''
# New function to stream video files
def stream_video(request, slug, pk):
    ad = get_object_or_404(Ad, slug=slug)
    ad_video = get_object_or_404(AdVideo, ad=ad, pk=pk)

    # Check if a video file exists and stream it
    if ad_video.video_file:
        file_path = ad_video.video_file.path

        from wsgiref.util import FileWrapper
        wrapper = FileWrapper(open(file_path, 'rb'))
        response = HttpResponse(wrapper, content_type='video/mp4')
        response['Content-Length'] = ad_video.video_file.size
        # Content-Disposition is usually set to 'inline' to stream in the browser
        response['Content-Disposition'] = f'inline; filename="{ad_video.video_file.name.split("/")[-1]}"'
        return response

    # Handle cases where there is no file, only a URL (which shouldn't happen with this view)
    return HttpResponse("No video file found for this ad.", status=404)


class CommentCreateView(LoginRequiredMixin, View):
    def post(self, request, slug):
        ad = get_object_or_404(Ad, slug=slug)
        comment_text = request.POST.get('comment')
        if comment_text:
            Comment(text=comment_text, owner=request.user, ad=ad).save()
        return redirect(reverse('ads:ad_detail', args=[slug]))

class CommentDeleteView(OwnerDeleteView):
    model = Comment
    template_name = "ads/comment_delete.html"

    def get_object(self, queryset=None):
        # Use a more robust lookup to find the comment by its pk
        pk = self.kwargs.get(self.pk_url_kwarg)
        return get_object_or_404(Comment, pk=pk, owner=self.request.user)

    def get_success_url(self):
        ad = self.object.ad
        return reverse('ads:ad_detail', args=[ad.slug])

@method_decorator(csrf_exempt, name='dispatch')
class AddFavoriteView(LoginRequiredMixin, View):
    def post(self, request, slug):
        ad = get_object_or_404(Ad, slug=slug)
        try:
            Fav.objects.create(user=request.user, ad=ad)
        except IntegrityError:
            pass
        return HttpResponse()

@method_decorator(csrf_exempt, name='dispatch')
class DeleteFavoriteView(LoginRequiredMixin, View):
    def post(self, request, slug):
        ad = get_object_or_404(Ad, slug=slug)
        try:
            Fav.objects.get(user=request.user, ad=ad).delete()
        except Fav.DoesNotExist:
            pass
        return HttpResponse()


#class CompanyDetailsView(TemplateView):
#    template_name = 'ads/company_details.html'


class FirmDetailsView(TemplateView):
    def get(self, request, *args, **kwargs):
        # Check if a language change has been requested in the URL
        lang_code = request.GET.get('lang_code')
        if lang_code:
            translation.activate(lang_code)
            request.session[translation.LANGUAGE_SESSION_KEY] = lang_code
            response = redirect(request.GET.get('next', '/'))  # Redirect after language change
            return response

        # Get the current language from the request
        lang = translation.get_language()

        # Choose the correct template based on the active language
        #if lang == 'en':
        #    self.template_name = 'ads/ad_detail_en.html'
        #else:
        #    self.template_name = 'ads/ad_detail_uk.html'

        if lang == 'en':
            self.template_name = 'ads/firm_details_en.html'
        elif lang == 'uk':
            self.template_name = 'ads/firm_details_uk.html'
        elif lang == 'es':
            self.template_name = 'ads/firm_details_es.html'
        elif lang == 'pt':
            self.template_name = 'ads/firm_details_pt.html'
        elif lang == 'de':
            self.template_name = 'ads/firm_details_de.html'
        elif lang == 'ar':
            self.template_name = 'ads/firm_details_ar.html'
        else:
            self.template_name = 'ads/firm_details_en.html'

        return super().get(request, *args, **kwargs)
        #return render(request, template_name)


#class EngineeringVariationsView(TemplateView):
#    template_name = 'ads/engineering_variations.html'


#class EngineeringVariationsView(TemplateView):
#    def get(self, request, *args, **kwargs):
        # Get the current language from the request
#        lang = translation.get_language()

        # Choose the correct template based on the active language
#        if lang == 'en':
#            template_name = 'ads/engineering_variations_en.html'
#        else:
#            template_name = 'ads/engineering_variations_uk.html'

#        return render(request, template_name)



class EngineeringVariationsView(TemplateView):
    def get(self, request, *args, **kwargs):
        # Check if a language change has been requested in the URL
        lang_code = request.GET.get('lang_code')
        if lang_code:
            translation.activate(lang_code)
            request.session[translation.LANGUAGE_SESSION_KEY] = lang_code
            response = redirect(request.GET.get('next', '/'))  # Redirect after language change
            return response

        # Get the current language from the request
        lang = translation.get_language()

        # Choose the correct template based on the active language
        #if lang == 'en':
        #    self.template_name = 'ads/ad_detail_en.html'
        #else:
        #    self.template_name = 'ads/ad_detail_uk.html'

        if lang == 'en':
            self.template_name = 'ads/coding_variations_en.html'
        elif lang == 'uk':
            self.template_name = 'ads/coding_variations_uk.html'
        elif lang == 'es':
            self.template_name = 'ads/coding_variations_es.html'
        elif lang == 'pt':
            self.template_name = 'ads/coding_variations_pt.html'
        elif lang == 'de':
            self.template_name = 'ads/coding_variations_de.html'
        elif lang == 'ar':
            self.template_name = 'ads/coding_variations_ar.html'
        else:
            self.template_name = 'ads/coding_variations_en.html'

        return super().get(request, *args, **kwargs)
        #return render(request, template_name)


#class MicroservicesPeculiaritiesView(TemplateView):
#    template_name = 'ads/microservices_peculiarities.html'  # Adjust the path if needed

class MicroservicesPeculiaritiesView(TemplateView):
    def get(self, request, *args, **kwargs):
        # Check if a language change has been requested in the URL
        lang_code = request.GET.get('lang_code')
        if lang_code:
            translation.activate(lang_code)
            request.session[translation.LANGUAGE_SESSION_KEY] = lang_code
            response = redirect(request.GET.get('next', '/'))  # Redirect after language change
            return response

        # Get the current language from the request
        lang = translation.get_language()

        if lang == 'en':
            self.template_name = 'ads/microservices_peculiarities_en.html'
        elif lang == 'uk':
            self.template_name = 'ads/microservices_peculiarities_uk.html'
        elif lang == 'es':
            self.template_name = 'ads/microservices_peculiarities_es.html'
        elif lang == 'pt':
            self.template_name = 'ads/microservices_peculiarities_pt.html'
        elif lang == 'de':
            self.template_name = 'ads/microservices_peculiarities_de.html'
        elif lang == 'ar':
            self.template_name = 'ads/microservices_peculiarities_ar.html'
        else:
            self.template_name = 'ads/microservices_peculiarities_en.html'

        return super().get(request, *args, **kwargs)
        #return render(request, template_name)


#class ProgrammingAuditView(TemplateView):
#    template_name = 'ads/programming_audit.html'

class ApplicationsFeaturesView(TemplateView):
    def get(self, request, *args, **kwargs):
        # Check if a language change has been requested in the URL
        lang_code = request.GET.get('lang_code')
        if lang_code:
            translation.activate(lang_code)
            request.session[translation.LANGUAGE_SESSION_KEY] = lang_code
            response = redirect(request.GET.get('next', '/'))  # Redirect after language change
            return response

        # Get the current language from the request
        lang = translation.get_language()

        # Choose the correct template based on the active language
        #if lang == 'en':
        #    template_name = 'ads/programming_features_en.html'
        #else:
        #    template_name = 'ads/programming_features_uk.html'

        if lang == 'en':
            self.template_name = 'ads/programming_features_en.html'
        elif lang == 'uk':
            self.template_name = 'ads/programming_features_uk.html'
        elif lang == 'es':
            self.template_name = 'ads/programming_features_es.html'
        elif lang == 'pt':
            self.template_name = 'ads/programming_features_pt.html'
        elif lang == 'de':
            self.template_name = 'ads/programming_features_de.html'
        elif lang == 'ar':
            self.template_name = 'ads/programming_features_ar.html'
        else:
            self.template_name = 'ads/programming_features_en.html'

        return super().get(request, *args, **kwargs)
        #return render(request, template_name)




class DeveloperFeaturesView(TemplateView):
    def get(self, request, *args, **kwargs):
        # Check if a language change has been requested in the URL
        lang_code = request.GET.get('lang_code')
        if lang_code:
            translation.activate(lang_code)
            request.session[translation.LANGUAGE_SESSION_KEY] = lang_code
            response = redirect(request.GET.get('next', '/'))  # Redirect after language change
            return response

        # Get the current language from the request
        lang = translation.get_language()

        # Choose the correct template based on the active language
        #if lang == 'en':
        #    template_name = 'ads/programming_features_en.html'
        #else:
        #    template_name = 'ads/programming_features_uk.html'

        if lang == 'en':
            self.template_name = 'ads/developer_features_en.html'
        elif lang == 'uk':
            self.template_name = 'ads/developer_features_uk.html'
        elif lang == 'es':
            self.template_name = 'ads/developer_features_es.html'
        elif lang == 'pt':
            self.template_name = 'ads/developer_features_pt.html'
        elif lang == 'de':
            self.template_name = 'ads/developer_features_de.html'
        elif lang == 'ar':
            self.template_name = 'ads/developer_features_ar.html'
        else:
            self.template_name = 'ads/developer_features_en.html'

        return super().get(request, *args, **kwargs)
        #return render(request, template_name)

class AboutSoftView(TemplateView):
    def get(self, request, *args, **kwargs):
        # Check if a language change has been requested in the URL
        lang_code = request.GET.get('lang_code')
        if lang_code:
            translation.activate(lang_code)
            request.session[translation.LANGUAGE_SESSION_KEY] = lang_code
            response = redirect(request.GET.get('next', '/'))  # Redirect after language change
            return response

        # Get the current language from the request
        lang = translation.get_language()

        # Choose the correct template based on the active language
        #if lang == 'en':
        #    template_name = 'ads/programming_features_en.html'
        #else:
        #    template_name = 'ads/programming_features_uk.html'

        if lang == 'en':
            self.template_name = 'ads/about_en.html'
        elif lang == 'uk':
            self.template_name = 'ads/about_uk.html'
        elif lang == 'es':
            self.template_name = 'ads/about_es.html'
        elif lang == 'pt':
            self.template_name = 'ads/about_pt.html'
        elif lang == 'de':
            self.template_name = 'ads/about_de.html'
        elif lang == 'ar':
            self.template_name = 'ads/about_ar.html'
        else:
            self.template_name = 'ads/about_en.html'

        return super().get(request, *args, **kwargs)
        #return render(request, template_name)



#class ProductRequirementsDocumentView(TemplateView):
#    template_name = 'ads/product_requirements_document.html'

class ApplicationRequirementsDocumentView(TemplateView):
    def get(self, request, *args, **kwargs):
        # Check if a language change has been requested in the URL
        lang_code = request.GET.get('lang_code')
        if lang_code:
            translation.activate(lang_code)
            request.session[translation.LANGUAGE_SESSION_KEY] = lang_code
            response = redirect(request.GET.get('next', '/'))  # Redirect after language change
            return response

        # Get the current language from the request
        lang = translation.get_language()

        if lang == 'en':
            self.template_name = 'ads/coding_requirements_en.html'
        elif lang == 'uk':
            self.template_name = 'ads/coding_requirements_uk.html'
        elif lang == 'es':
            self.template_name = 'ads/coding_requirements_es.html'
        elif lang == 'pt':
            self.template_name = 'ads/coding_requirements_pt.html'
        elif lang == 'de':
            self.template_name = 'ads/coding_requirements_de.html'
        elif lang == 'ar':
            self.template_name = 'ads/coding_requirements_ar.html'
        else:
            self.template_name = 'ads/coding_requirements_en.html'

        return super().get(request, *args, **kwargs)
        #return render(request, template_name)

#class EngineeringApplicationsView(TemplateView):
#    template_name = 'ads/engineering_applications.html'

class ComponentsSpecificationDocumentView(TemplateView):
    def get(self, request, *args, **kwargs):
        # Check if a language change has been requested in the URL
        lang_code = request.GET.get('lang_code')
        if lang_code:
            translation.activate(lang_code)
            request.session[translation.LANGUAGE_SESSION_KEY] = lang_code
            response = redirect(request.GET.get('next', '/'))  # Redirect after language change
            return response

        # Get the current language from the request
        lang = translation.get_language()

        if lang == 'en':
            self.template_name = 'ads/components_specification_en.html'
        elif lang == 'uk':
            self.template_name = 'ads/components_specification_uk.html'
        elif lang == 'es':
            self.template_name = 'ads/components_specification_es.html'
        elif lang == 'pt':
            self.template_name = 'ads/components_specification_pt.html'
        elif lang == 'de':
            self.template_name = 'ads/components_specification_de.html'
        elif lang == 'ar':
            self.template_name = 'ads/components_specification_ar.html'
        else:
            self.template_name = 'ads/components_specification_en.html'

        return super().get(request, *args, **kwargs)

    # INDENTED BY 4 SPACES: Now properly contained inside the Class!
    def get_context_data(self, **kwargs):
        """
        Injects variables directly into the template context.
        Converts Graphviz SVGs into safe Base64 Data URIs to guarantee browser rendering.
        """
        # Call the base implementation first to get existing context
        context = super().get_context_data(**kwargs)

        # Dictionary mapping context keys to their respective generator functions
        graph_generators = {
            'graph_data': generate_certificate_graph,
            'blazor_graph_data': generate_blazor_components_graph,
            'rmi_graph_data': generate_java_rmi_architecture_graph,
            'socket_db_graph_data': generate_db_socket_architecture_graph,
            'ws_rpc_graph_data': generate_websocket_rpc_architecture_graph,
            'swift_udp_graph_data': generate_swiftui_udp_architecture_graph,
            'rtsp_rtp_graph_data': generate_rtsp_rtp_streaming_graph,
            'php_mongo_graph_data': generate_php_mongodb_socket_graph,
            'java_rest_graph_data': generate_java_rest_api_cluster_graph,
            'flutter_ajax_graph_data': generate_flutter_ajax_nested_table_graph,
            'redux_thunk_graph_data': generate_redux_async_thunk_graph,
            'grpc_protobuf_graph_data': generate_dotnet_grpc_protobuf_graph,
            'expo_fetch_graph_data': generate_expo_fetch_pipeline_graph,
        }

        for context_key, generator_func in graph_generators.items():
            try:
                # Inside the loop blocks
                raw_svg = generator_func()
                if raw_svg:
                    b64_encoded = base64.b64encode(raw_svg.encode('utf-8')).decode('utf-8')
                    context[context_key] = f"data:image/svg+xml;base64,{b64_encoded}"
                else:
                    context[context_key] = None

            except (NameError, AttributeError) as fn_err:
                context[context_key] = None
                print(f"Graph pipeline warning: Function is not defined. Skipping. Error: {fn_err}")

            except Exception as e:
                context[context_key] = None
                print(f"Failed to generate layout for {context_key}: {str(e)}")

        context['version'] = '1.1'
        return context


class ComponentGraphsBatchApiView(View):
    def get(self, request, *args, **kwargs):
        try:
            graphs_payload = {
                'graph_data': {'nodes': 5, 'uptime_pct': 99.9, 'failures': 0},
                'blazor_graph_data': {'components': 12, 'render_ms': 45},
                'rmi_graph_data': {'active_sockets': 3, 'latency_ms': 12},
                'socket_db_graph_data': {'pool_size': 20, 'idle_connections': 14},
                'ws_rpc_graph_data': {'active_clients': 150, 'messages_per_sec': 450},
                'swift_udp_graph_data': {'packets_sent': 5000, 'packet_loss_pct': 0.02},
                'rtsp_rtp_graph_data': {'bitrate_kbps': 2500, 'fps': 60},
                'php_mongo_graph_data': {'queries_per_sec': 85, 'avg_query_ms': 4},
                'java_rest_graph_data': {'active_nodes': 4, 'load_balancing_status': 'optimal'},
                'flutter_ajax_graph_data': {'rows_rendered': 250, 'fetch_latency_ms': 80},
                'redux_thunk_graph_data': {'dispatched_actions': 42, 'state_updates': 42},
                'grpc_protobuf_graph_data': {'payload_size_bytes': 256, 'compression_ratio': '4:1'},
                'expo_fetch_graph_data': {'pipeline_depth': 6, 'cache_hits': 18}
            }
            return JsonResponse({'status': 'success', 'graphs': graphs_payload})
        except Exception as e:
            return JsonResponse({'status': 'error', 'message': str(e)}, status=500)

#class TermsAndConditionsView(TemplateView):
#    template_name = 'ads/terms_and_conditions.html'

class TermsAndConditionsView(TemplateView):
    def get(self, request, *args, **kwargs):
        # Check if a language change has been requested in the URL
        lang_code = request.GET.get('lang_code')
        if lang_code:
            translation.activate(lang_code)
            request.session[translation.LANGUAGE_SESSION_KEY] = lang_code
            response = redirect(request.GET.get('next', '/'))  # Redirect after language change
            return response

        # Get the current language from the request
        lang = translation.get_language()

        if lang == 'en':
            self.template_name = 'ads/statements_and_conditions_en.html'
        elif lang == 'uk':
            self.template_name = 'ads/statements_and_conditions_uk.html'
        elif lang == 'es':
            self.template_name = 'ads/terms_and_conditions_es.html'
        elif lang == 'pt':
            self.template_name = 'ads/terms_and_conditions_pt.html'
        elif lang == 'de':
            self.template_name = 'ads/terms_and_conditions_de.html'
        elif lang == 'ar':
            self.template_name = 'ads/terms_and_conditions_ar.html'
        else:
            self.template_name = 'ads/statements_and_conditions_en.html'

        return super().get(request, *args, **kwargs)
        #return render(request, template_name)

#class ApplicationDevelopmentFAQView(TemplateView):
#    template_name = 'ads/application_development_faq.html'

class FrequentlyAskedQuestionsView(TemplateView):
    def get(self, request, *args, **kwargs):
        # Check if a language change has been requested in the URL
        lang_code = request.GET.get('lang_code')
        if lang_code:
            translation.activate(lang_code)
            request.session[translation.LANGUAGE_SESSION_KEY] = lang_code
            response = redirect(request.GET.get('next', '/'))  # Redirect after language change
            return response

        # Get the current language from the request
        lang = translation.get_language()

        if lang == 'en':
            self.template_name = 'ads/common_terms_en.html'
        elif lang == 'uk':
            self.template_name = 'ads/common_terms_uk.html'
        elif lang == 'es':
            self.template_name = 'ads/common_terms_es.html'
        elif lang == 'pt':
            self.template_name = 'ads/common_terms_pt.html'
        elif lang == 'de':
            self.template_name = 'ads/common_terms_de.html'
        elif lang == 'ar':
            self.template_name = 'ads/common_terms_ar.html'
        else:
            self.template_name = 'ads/common_terms_en.html'

        return super().get(request, *args, **kwargs)
        #return render(request, template_name)

#class ConfidentialityTermsView(TemplateView):
#    template_name = 'ads/confidentiality_terms.html'

"""
class TravelRecommendationView(TemplateView):
    template_name = 'ads/travel_recommendation.html'

    def get(self, request, *args, **kwargs):
        lang_code = request.GET.get('lang_code')
        if lang_code and translation.check_for_language(lang_code):
            translation.activate(lang_code)
            request.session[translation.LANGUAGE_SESSION_KEY] = lang_code
            response = redirect(request.GET.get('next', '/'))
            return response

        # The TemplateView's default behavior will handle rendering the template
        # based on the active language and the template_name attribute.
        return super().get(request, *args, **kwargs)

class AboutView(TemplateView):
    template_name = 'ads/about.html'

    def get(self, request, *args, **kwargs):
        lang_code = request.GET.get('lang_code')
        if lang_code and translation.check_for_language(lang_code):
            translation.activate(lang_code)
            request.session[translation.LANGUAGE_SESSION_KEY] = lang_code
            response = redirect(request.GET.get('next', '/'))
            return response

        # The TemplateView's default behavior will handle rendering the template
        # based on the active language and the template_name attribute.
        return super().get(request, *args, **kwargs)

class ContactView(TemplateView):
    template_name = 'ads/contact.html'

    def get(self, request, *args, **kwargs):
        lang_code = request.GET.get('lang_code')
        if lang_code and translation.check_for_language(lang_code):
            translation.activate(lang_code)
            request.session[translation.LANGUAGE_SESSION_KEY] = lang_code
            response = redirect(request.GET.get('next', '/'))
            return response

        # The TemplateView's default behavior will handle rendering the template
        # based on the active language and the template_name attribute.
        return super().get(request, *args, **kwargs)
"""
class ConfidentialityTermsView(TemplateView):
    def get(self, request, *args, **kwargs):
        # Check if a language change has been requested in the URL
        lang_code = request.GET.get('lang_code')
        if lang_code:
            translation.activate(lang_code)
            request.session[translation.LANGUAGE_SESSION_KEY] = lang_code
            response = redirect(request.GET.get('next', '/'))  # Redirect after language change
            return response

        # Get the current language from the request
        lang = translation.get_language()

        if lang == 'en':
            self.template_name = 'ads/confidentiality_terms_en.html'
        elif lang == 'uk':
            self.template_name = 'ads/confidentiality_terms_uk.html'
        elif lang == 'es':
            self.template_name = 'ads/confidentiality_terms_es.html'
        elif lang == 'pt':
            self.template_name = 'ads/confidentiality_terms_pt.html'
        elif lang == 'de':
            self.template_name = 'ads/confidentiality_terms_de.html'
        elif lang == 'ar':
            self.template_name = 'ads/confidentiality_terms_ar.html'
        else:
            self.template_name = 'ads/confidentiality_terms_en.html'

        return super().get(request, *args, **kwargs)
        #return render(request, template_name)

#class CookiesTermsView(TemplateView):
#    template_name = 'ads/cookies_terms.html'  # Point to your cookies terms template

class SoftwareDeveloperCertificateView(TemplateView):
    def get(self, request, *args, **kwargs):
        # Check if a language change has been requested in the URL
        lang_code = request.GET.get('lang_code')
        if lang_code:
            translation.activate(lang_code)
            request.session[translation.LANGUAGE_SESSION_KEY] = lang_code
            response = redirect(request.GET.get('next', '/'))  # Redirect after language change
            return response

        # Get the current language from the request
        lang = translation.get_language()

        # Choose the correct template based on the active language
        #if lang == 'en':
        #    self.template_name = 'ads/ad_detail_en.html'
        #else:
        #    self.template_name = 'ads/ad_detail_uk.html'

        if lang == 'en':
            self.template_name = 'ads/software_developer_certificate_en.html'
        elif lang == 'uk':
            self.template_name = 'ads/software_developer_certificate_uk.html'
        elif lang == 'es':
            self.template_name = 'ads/software_developer_certificate_es.html'
        elif lang == 'pt':
            self.template_name = 'ads/software_developer_certificate_pt.html'
        elif lang == 'de':
            self.template_name = 'ads/software_developer_certificate_de.html'
        elif lang == 'ar':
            self.template_name = 'ads/software_developer_certificate_ar.html'
        else:
            self.template_name = 'ads/software_developer_certificate_en.html'

        return super().get(request, *args, **kwargs)



from django.views.generic import TemplateView
from django.urls import reverse
from django.shortcuts import redirect
from django.utils import translation
from django.conf import settings
from django.utils.translation import gettext_lazy as _
#from .sitemaps import StaticSitemap, CategorySitemap # 🌟 New: Import CategorySitemap
from .models import Category, UserCategoryPreference # 🌟 New: Import Category model



from django.db import models
from django.utils.translation import gettext_lazy as _

# !!! IMPORTANT: You must import your main sitemaps dictionary here !!!
# Replace 'your_project.sitemaps' with the actual path to your sitemaps file.
#from .sitemaps import sitemaps_dictionary

# WARNING: You MUST ensure you have 'from your_project.sitemaps import StaticSitemap'
# and other necessary imports (reverse, models, settings, translation, TemplateView)
# at the top of your views.py file for this code to run.

class SitemapView(TemplateView):
    template_name = 'ads/site_map.html'
    sitemaps = None

    def get_template_names(self):
        """Dynamically selects a template based on the active language."""
        lang = translation.get_language()
        return [
            f'ads/site_map_{lang}.html',
            self.template_name
        ]

    # --- 2. Context Data Preparation (Including Sitemap Logic) ---
    def get_context_data(self, **kwargs):
        context = super().get_context_data(**kwargs)

        # Dictionary of SVG icons for each group (Retained original logic)
        svg_icons = {
            _("Ads"): '<svg xmlns="http://www.w3.org/2000/svg" width="32" height="32" viewBox="0 0 640 512" fill="#664343" stroke="currentColor" stroke-width="40" stroke-linecap="round" stroke-linejoin="round" class="feather feather-database"><path d="M128 32C92.7 32 64 60.7 64 96l0 240 64 0 0-240 384 0 0 240 64 0 0-240c0-35.3-28.7-64-64-64L128 32zM19.2 384C8.6 384 0 392.6 0 403.2 0 445.6 34.4 480 76.8 480l486.4 0c42.4 0 76.8-34.4 76.8-76.8 0-10.6-8.6-19.2-19.2-19.2L19.2 384z"/></svg>',
            _("Main Navigation"): '<svg xmlns="http://www.w3.org/2000/svg" width="32" height="32" viewBox="0 0 32 32" fill="#664343" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" class="feather feather-home"><path d="M3 9l9-7 9 7v11a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2z"></path><polyline points="9 22 9 12 15 12 15 22"></polyline></svg>',
            _("Miscellaneous"): '<svg xmlns="http://www.w3.org/2000/svg" width="32" height="32" viewBox="0 0 32 32" fill="#664343" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" class="feather feather-book-open"><path d="M2 3h6a4 4 0 0 1 4 4v14a3 3 0 0 0-3-3H2z"></path><path d="M22 3h-6a4 4 0 0 0-4 4v14a3 3 0 0 1 3-3h7z"></path></svg>',
            _("Engineering & Documentation"): '<svg xmlns="http://www.w3.org/2000/svg" width="32" height="32" viewBox="0 0 32 32" fill="#664343" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" class="feather feather-code"><polyline points="16 18 22 12 16 6"></polyline><polyline points="8 6 2 12 8 18"></polyline></svg>',
            _("Checkout Flow"): '<svg xmlns="http://www.w3.org/2000/svg" width="32" height="32" viewBox="0 0 32 32" fill="#664343" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" class="feather feather-shopping-cart"><circle cx="9" cy="21" r="1"></circle><circle cx="20" cy="21" r="1"></circle><path d="M1 1h4l2.68 13.39a2 2 0 0 0 2 1.61h9.72a2 2 0 0 0 2-1.61L23 6H6"></path></svg>',
            _("Data & Visualization"):'<svg xmlns="http://www.w3.org/2000/svg" width="32" height="32" viewBox="0 0 24 24" fill="#664343" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" class="feather feather-pie-chart"><path d="M21.21 15.89A10 10 0 1 1 8 2.83"></path><path d="M22 12A10 10 0 0 0 12 2v10z"></path></svg>',
            _("Booking & Services"): '<svg xmlns="http://www.w3.org/2000/svg" width="32" height="32" viewBox="0 0 24 24" fill="#664343" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" class="feather feather-calendar-check"><rect x="3" y="4" width="18" height="18" rx="2" ry="2"></rect><line x1="16" y1="2" x2="16" y2="6"></line><line x1="8" y1="2" x2="8" y2="6"></line><line x1="3" y1="10" x2="21" y2="10"></line><polyline points="9 16 12 19 19 8"></polyline></svg>',
            _("User Preferences"): '<svg xmlns="http://www.w3.org/2000/svg" width="32" height="32" viewBox="0 0 32 32" fill="#664343" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" class="feather feather-star"><polygon points="12 2 15.09 8.26 22 9.27 17 14.14 18.18 21.02 12 17.77 5.82 21.02 7 14.14 2 9.27 8.91 8.26 12 2"></polygon></svg>',
            _("Product Categories"): '<svg xmlns="http://www.w3.org/2000/svg" width="32" height="32" viewBox="0 0 32 32" fill="#664343" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" class="feather feather-archive"><polyline points="21 8 21 21 3 21 3 8"></polyline><rect x="1" y="3" width="22" height="5"></rect><line x1="10" y1="12" x2="14" y2="12"></line></svg>',
            _("Top 20 Most Selected Applications"): '<svg xmlns="http://www.w3.org/2000/svg" width="32" height="32" viewBox="0 0 32 32" fill="#664343" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" class="feather feather-star"><polygon points="12 2 15.09 8.26 22 9.27 17 14.14 18.18 21.02 12 17.77 5.82 21.02 7 14.14 2 9.27 8.91 8.26 12 2"></polygon></svg>',
            _("Popular Applications"): '<svg xmlns="http://www.w3.org/2000/svg" width="48" height="48" fill="currentColor" class="bi bi-terminal" viewBox="0 0 32 32"><path d="M6 9a.5.5 0 0 1 .5-.5h3a.5.5 0 0 1 0 1h-3A.5.5 0 0 1 6 9M3.854 4.146a.5.5 0 1 0-.708.708L4.793 6.5 3.146 8.146a.5.5 0 1 0 .708.708l2-2a.5.5 0 0 0 0-.708z"/><path d="M2 1a2 2 0 0 0-2 2v10a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V3a2 2 0 0 0-2-2zm12 1a1 1 0 0 1 1 1v10a1 1 0 0 1-1 1H2a1 1 0 0 1-1-1V3a1 1 0 0 1 1-1z"/></svg>',
            _("Application Availability"): '<svg xmlns="http://www.w3.org/2000/svg" width="32" height="32" viewBox="0 0 24 24" fill="#664343" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" class="feather feather-check-circle"><path d="M22 11.08V12a10 10 0 1 1-5.93-9.14"></path><polyline points="22 4 12 14.01 9 11.01"></polyline></svg>',
            _("Highlight Stages"): '<svg xmlns="http://www.w3.org/2000/svg" width="32" height="32" viewBox="0 0 24 24" fill="#664343" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" class="feather feather-activity"><polyline points="22 12 18 12 15 21 9 3 6 12 2 12"></polyline></svg>',
            _("Seasonal & Theme Collections"): '<svg xmlns="http://www.w3.org/2000/svg" width="20" height="20" viewBox="0 0 24 24" fill="#664343" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" class="feather feather-calendar mr-2 mt-1 flex-shrink-0"><rect x="3" y="4" width="18" height="18" rx="2" ry="2"></rect><line x1="16" y1="2" x2="16" y2="6"></line><line x1="8" y1="2" x2="8" y2="6"></line><line x1="3" y1="10" x2="21" y2="10"></line></svg>',
            _("Price & Quality Ranges"): '<svg xmlns="http://www.w3.org/2000/svg" width="32" height="32" viewBox="0 0 24 24" fill="#664343" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" class="feather feather-bar-chart-2"><line x1="18" y1="20" x2="18" y2="10"></line><line x1="12" y1="20" x2="12" y2="4"></line><line x1="6" y1="20" x2="6" y2="14"></line></svg>',
            _("Application Conditions"): '<svg xmlns="http://www.w3.org/2000/svg" width="32" height="32" viewBox="0 0 24 24" fill="#664343" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" class="feather feather-sliders"><line x1="4" y1="21" x2="4" y2="14"></line><line x1="4" y1="10" x2="4" y2="3"></line><line x1="12" y1="21" x2="12" y2="12"></line><line x1="12" y1="8" x2="12" y2="3"></line><line x1="20" y1="21" x2="20" y2="16"></line><line x1="20" y1="12" x2="20" y2="3"></line><line x1="1" y1="14" x2="7" y2="14"></line><line x1="9" y1="8" x2="15" y2="8"></line><line x1="17" y1="16" x2="23" y2="16"></line></svg>',
            _("Text Preferences"): '<svg xmlns="http://www.w3.org/2000/svg" width="32" height="32" viewBox="0 0 24 24" fill="#664343" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" class="feather feather-globe"><circle cx="12" cy="12" r="10"></circle><line x1="2" y1="12" x2="22" y2="12"></line><path d="M12 2a15.3 15.3 0 0 1 4 10 15.3 15.3 0 0 1-4 10 15.3 15.3 0 0 1-4-10 15.3 15.3 0 0 1 4-10z"></path></svg>',
            _("Functionality"): '<svg xmlns="http://www.w3.org/2000/svg" width="32" height="32" viewBox="0 0 24 24" fill="#664343" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" class="feather feather-trello"><rect x="3" y="3" width="18" height="18" rx="2" ry="2"></rect><path d="M7 10h5"></path><path d="M12 10h5"></path><path d="M7 15h5"></path><path d="M12 15h5"></path></svg>',
            _("Target Audience"): '<svg xmlns="http://www.w3.org/2000/svg" width="32" height="32" viewBox="0 0 24 24" fill="#664343" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" class="feather feather-users mr-2 text-blue-600"><path d="M17 21v-2a4 4 0 0 0-4-4H5a4 4 0 0 0-4 4v2"></path><circle cx="9" cy="7" r="4"></circle><path d="M23 21v-2a4 4 0 0 0-3-3.87"></path><path d="M16 3.13a4 4 0 0 1 0 7.75"></path></svg>',
            _("Operating Systems"): '<svg xmlns="http://www.w3.org/2000/svg" width="32" height="32" viewBox="0 0 24 24" fill="#664343" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" class="feather feather-monitor"><rect x="2" y="3" width="20" height="14" rx="2" ry="2"></rect><line x1="8" y1="21" x2="16" y2="21"></line><line x1="12" y1="17" x2="12" y2="21"></line></svg>',
            _("Computer Components"): '<svg xmlns="http://www.w3.org/2000/svg" width="32" height="32" viewBox="0 0 24 24" fill="#664343" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" class="feather feather-cpu"><rect x="4" y="4" width="16" height="16" rx="2" ry="2"></rect><rect x="9" y="9" width="6" height="6"></rect><line x1="9" y1="1" x2="9" y2="4"></line><line x1="15" y1="1" x2="15" y2="4"></line><line x1="9" y1="20" x2="9" y2="23"></line><line x1="15" y1="20" x2="15" y2="23"></line><line x1="20" y1="9" x2="23" y2="9"></line><line x1="20" y1="15" x2="23" y2="15"></line><line x1="1" y1="9" x2="4" y2="9"></line><line x1="1" y1="15" x2="4" y2="15"></line></svg>',
            _("Compatible Device Type"): '<svg xmlns="http://www.w3.org/2000/svg" width="32" height="32" viewBox="0 0 24 24" fill="#664343" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" class="feather feather-monitor-mobile"><rect x="2" y="3" width="10" height="14" rx="2" ry="2"></rect><line x1="8" y1="21" x2="8" y2="17"></line><line x1="12" y1="17" x2="2" y2="17"></line><path d="M17 14V10a2 2 0 0 0-2-2h-3v8h3a2 2 0 0 0 2-2z"></path><line x1="15" y1="18" x2="15" y2="21"></line></svg>',
            _("Performance Classification"): '<svg xmlns="http://www.w3.org/2000/svg" width="32" height="32" viewBox="0 0 24 24" fill="#664343" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M13 2L3 12h5l-1 8 8-6h5l-7-6z"/><path d="M18 12v6l3-2"/></svg>',
            _("Product Special Features"): '<svg xmlns="http://www.w3.org/2000/svg" width="32" height="32" fill="currentColor" class="bi bi-clipboard2-data-fill" viewBox="0 0 24 24"><path d="M10 .5a.5.5 0 0 0-.5-.5h-3a.5.5 0 0 0-.5.5.5.5 0 0 1-.5.5.5.5 0 0 0-.5.5V2a.5.5 0 0 0 .5.5h5A.5.5 0 0 0 11 2v-.5a.5.5 0 0 0-.5-.5.5.5 0 0 1-.5-.5"/> <path d="M4.085 1H3.5A1.5 1.5 0 0 0 2 2.5v12A1.5 1.5 0 0 0 3.5 16h9a1.5 1.5 0 0 0 1.5-1.5v-12A1.5 1.5 0 0 0 12.5 1h-.585q.084.236.085.5V2a1.5 1.5 0 0 1-1.5 1.5h-5A1.5 1.5 0 0 1 4 2v-.5q.001-.264.085-.5M10 7a1 1 0 1 1 2 0v5a1 1 0 1 1-2 0zm-6 4a1 1 0 1 1 2 0v1a1 1 0 1 1-2 0zm4-3a1 1 0 0 1 1 1v3a1 1 0 1 1-2 0V9a1 1 0 0 1 1-1"/></svg>',
            _("Runtime Metric"): '<svg xmlns="http://www.w3.org/2000/svg" width="32" height="32" viewBox="0 0 24 24" fill="#664343" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" class="feather feather-activity mr-3"><polyline points="22 12 18 12 15 21 9 3 6 12 2 12"></polyline></svg>',
            _("Navigational Quality Metrics"): '<svg xmlns="http://www.w3.org/2000/svg" width="32" height="32" viewBox="0 0 24 24" fill="#664343" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" class="feather feather-send"><line x1="22" y1="2" x2="11" y2="13"></line><polygon points="22 2 15 22 11 13 2 10 22 2"></polygon></svg>',
            _("Network Metrics"): '<svg xmlns="http://www.w3.org/2000/svg" width="32" height="32" viewBox="0 0 24 24" fill="#664343" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" class="feather feather-wifi"><path d="M5 12.55a11 11 0 0 1 14.08 0"></path><path d="M1.42 9a16 16 0 0 1 21.16 0"></path><path d="M8.53 16.11a6 6 0 0 1 6.95 0"></path><line x1="12" y1="20" x2="12.01" y2="20"></line></svg>',
            _("Scalability Options"): '<svg xmlns="http://www.w3.org/2000/svg" class="h-4 w-4 inline mr-1" viewBox="0 0 24 24" fill="#664343" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><rect x="2" y="2" width="20" height="8" rx="2" ry="2"/><rect x="2" y="14" width="20" height="8" rx="2" ry="2"/><line x1="6" y1="6" x2="6" y2="6"/><line x1="10" y1="6" x2="10" y2="6"/><line x1="6" y1="18" x2="6" y2="18"/></svg>',
        }
        context['svg_icons'] = svg_icons

        sitemaps_dictionary = self.sitemaps

        # Initialize containers
        grouped_sitemap = {}
        static_urls = []

        # --- SITEMAP PROCESSING LOOP ---
        try:
            # 1. Instantiate the static sitemap
            static_sitemap_instance = StaticSitemap()

            # 2. Iterate over its items (URL names) and generate locations/names
            for item in static_sitemap_instance.items():
                location = static_sitemap_instance.location(item)
                display_name = item.replace('_', ' ').title()
                static_urls.append({
                    'location': location,
                    'item': item,
                    'name': str(item).replace('_', ' ').title()
                    #'name': display_name
                })
        except Exception as e:
            print(f"Error generating Static Sitemap: {e}")
        # --- END FIX ---


        # --- DYNAMIC SITEMAP PROCESSING LOOP ---
        for name, sitemap_cls in sitemaps_dictionary.items():

            # Skip the 'static' sitemap name if it exists, as we handled it above
            if name == 'static':
                continue

            try:
                # Instantiate sitemap_instance
                sitemap_instance = sitemap_cls() if isinstance(sitemap_cls, type) else sitemap_cls
            except Exception:
                continue

            urls = []

            try:
                items = sitemap_instance.items()
                for item in items:
                    location = sitemap_instance.location(item)
                    display_name = getattr(item, 'title', getattr(item, 'name', str(item)))

                    item_data = {
                        'location': location,
                        'name': str(display_name).replace('_', ' ').title(),
                    }

                    # Add category-specific data (image URL)
                    if name == 'categories':
                        first_image_url = None
                        if hasattr(item, 'media'):
                            first_media_obj = item.media.all().first()
                            if first_media_obj and first_media_obj.image:
                                first_image_url = first_media_obj.image.url
                        item_data['first_image_url'] = first_image_url or settings.STATIC_URL + 'img/placeholder.jpg'

                    elif name == 'popularity':
                        # Placeholder for an icon/image URL if Popularity model had media
                        item_data['first_image_url'] = settings.STATIC_URL + 'img/popularity_icon.svg'
                        # You might also want to add a 'is_popularity' flag if needed for the template
                        item_data['is_popularity'] = True

                    urls.append(item_data)

            except Exception as e:
                print(f"Error processing sitemap group '{name}': {e}")

            # --- Collection Logic ---
            if urls:
                # 1. Check if the instance is the StaticSitemap class
                if isinstance(sitemap_instance, StaticSitemap):
                    # Collect all static URLs into the dedicated list for later grouping
                    static_urls.extend(urls)
                    continue

                # 2. Handle dynamic groups (non-StaticSitemap instances)
                elif name == 'top_favorites':
                    group_title = _("Top 20 Most Selected Applications")
                elif name == 'categories':
                    group_title = _("Product Categories")
                elif name == 'popularity':
                    group_title = _("Popular Applications")
                elif name == 'availability':
                    group_title = _("Application Availability")
                elif name == 'highlight_stage':
                    group_title = _("Highlight Stage")
                elif name == 'seasonality':
                    group_title = _("Seasonal & Theme Collections")
                elif name == 'price_range':
                    group_title = _("Price & Quality Ranges")
                elif name == 'application_condition':
                    group_title = _("Application Conditions")
                elif name == 'text_preference':
                    group_title = _("Text Preferences")
                elif name == 'functionality':
                    group_title = _("Functionality")
                elif name == 'target_audience':
                    group_title = _("Target Audience")
                elif name == 'operating_system':
                    group_title = _("Operating Systems")
                elif name == 'computer_component':
                    group_title = _("Computer Components")
                elif name == 'device_compatibility':
                    group_title = _("Compatible Device Type")
                elif name == 'apm_classification':
                    group_title = _("Performance Classification")
                elif name == 'special_features':
                    group_title = _("Product Special Features")
                elif name == 'stability_options':
                    group_title = _("Runtime Metric")
                elif name == 'navigational_quality':
                    group_title = _("Navigational Quality Metrics")
                elif name == 'network_metrics':
                    group_title = _("Network Metrics")
                elif name == 'scalability_options':
                    group_title = _("Scalability Options")
                else:
                    # Default: Format the group name
                    group_title = name.replace('_', ' ').title()

                # Add the dynamic group to the dictionary
                if group_title not in grouped_sitemap:
                    grouped_sitemap[group_title] = urls

        # --- Group Static URLs ---
        # Call the helper method to group the collected static URLs
        self._group_static_urls(static_urls, grouped_sitemap)

        # --- Process User Preferences (Manual/Static Section) ---
        user_preference_urls = []
        availability_urls = []
        highlight_stage_urls = []
        seasonality_urls = []
        price_range_urls = []
        text_preference_urls = []
        functionality_urls = []
        target_audience_urls = []
        operating_system_urls = []
        computer_component_urls = []
        device_compatibility_urls = []
        apm_classification_urls = []
        special_feature_urls = []
        stability_options_urls = []
        navigational_quality_urls = []
        network_metric_urls = []
        scalability_option_urls = []

        try:
            # Logic for User Preferences and Top Categories (retained from your code)
            user_preference_urls.append({
                'location': reverse('ads:user_preferences_list'),
                'name': _("Manage Your Preferences"),
                'is_config_page': True
            })

            top_favorites_categories = UserCategoryPreference.objects.filter(is_favorite=True)\
                .values('category__slug', 'category__name')\
                .annotate(count=models.Count('category'))\
                .order_by('-count')[:20]

            for fav in top_favorites_categories:
                user_preference_urls.append({
                    'location': reverse('ads:category_detail', kwargs={'slug': fav['category__slug']}),
                    'name': f"{fav['category__name'].title()} ({_('Popular')})",
                })

            # 1. Get all Availability objects, ordered by name
            availabilities = Availability.objects.all().order_by('status_name')

            # 2. Add the list of availability statuses
            for availability in availabilities:
                availability_urls.append({
                    'location': reverse('ads:availability_detail', kwargs={'slug': availability.slug}),
                    'name': availability.status_name,
                    'is_config_page': False
                })

            conditions = ApplicationCondition.objects.filter(is_active=True).order_by('order_level', 'condition_name')

            for condition in conditions:
                application_condition_urls.append({
                    # URL pattern must be 'ads:application_condition_detail'
                    'location': reverse('ads:application_condition_detail', kwargs={'slug': condition.slug}),
                    'name': condition.condition_name, # Use the condition name (High Performance, GDPR Compliance, etc.)
                    'is_config_page': False
                })

            price_ranges = PriceRange.objects.all().order_by('range_name')

            # 2. Add the list of price ranges
            for price_range in price_ranges:
                price_range_urls.append({
                    'location': reverse('ads:price_range_detail', kwargs={'slug': price_range.slug}),
                    'name': price_range.range_name,
                    'is_config_page': False
                })

            stages = HighlightStage.objects.filter(is_active=True).order_by('stage_name')

            # 2. Add the list of highlight stages
            for stage in stages:
                highlight_stage_urls.append({
                    # Assuming your app namespace is 'ads' and the URL name is 'highlight_stage_detail'
                    'location': reverse('ads:highlight_stage_detail', kwargs={'slug': stage.slug}),
                    'name': stage.name, # Use the stage name (New Released, Beta, etc.)
                    'is_config_page': False
                })

            seasons = Seasonality.objects.all().order_by('name')

            # 2. Add the list of seasonality types
            for season in seasons:
                seasonality_urls.append({
                    # Ensure the URL name matches the one you provided: 'seasonality_detail'
                    'location': reverse('ads:seasonality_detail', kwargs={'slug': season.slug}),
                    'name': season.name, # e.g., 'Demi-Saison', 'Limited Editions'
                    'is_config_page': False
                })

            preferences = TextPreference.objects.all().order_by('preference_name')

            for preference in preferences:
                text_preference_urls.append({
                    # URL pattern must be 'ads:text_preference_detail'
                    'location': reverse('ads:text_preference_detail', kwargs={'slug': preference.slug}),
                    'name': preference.preference_name,
                    'is_config_page': False
                })

            for functionality in functionalities:
                functionality_urls.append({
                    # URL pattern must be 'ads:functionality_detail' based on your view name
                    'location': reverse('ads:functionality_detail', kwargs={'slug': functionality.slug}),
                    'name': functionality.functionality_name,
                    'is_config_page': False
                })

            audiences = TargetAudience.objects.filter(is_active=True).order_by('audience_name')

            for audience in audiences:
                target_audience_urls.append({
                    # Use the URL name for the Target Audience Detail View you created
                    'location': reverse('ads:target_audience_detail', kwargs={'slug': audience.slug}),
                    'name': audience.audience_name,
                    'is_config_page': False
                })

            operating_system_list = OperatingSystem.objects.filter(is_active=True).order_by('name')

            for operating_system in operating_systems_list:
                operating_system_urls.append({
                    # NOTE: Assumes a URL pattern named 'os_detail' that accepts the primary key (pk) as 'slug'
                    #'location': reverse('os_detail', kwargs={'slug': os_obj.pk}),
                    'location': reverse('os_detail', kwargs={'slug': operating_system.slug}),
                    'name': f"{operating_system.manufacturer} {operating_system.name} {operating_system.version}",
                    'is_config_page': False
                })

            for computer_component in computer_components:
                computer_component_urls.append({
                    # NOTE: Assumes a URL pattern named 'component_detail' that accepts 'model_number' as 'slug'
                    'location': reverse('component_detail', kwargs={'slug': computer_component.slug}),
                    'name': component.name,
                    'is_config_page': False
                })

            device_compatibilities = DeviceCompatibility.objects.all().order_by('name')

            # 2. Add the list of device compatibility types
            for device in device_compatibilities:
                device_compatibility_urls.append({
                    'location': reverse('ads:device_compatibility_detail', kwargs={'slug': device.slug}),
                    'name': device.name,
                    'is_config_page': False
                })

            apm_classifications = ApplicationPerformanceManagement.objects.all().order_by('classification_name')

            # 2. Add the list of APM classification statuses to the URL list
            #    (Assuming 'apm_classification_urls' was initialized earlier)
            for apm_classification in apm_classifications:
                apm_classification_urls.append({
                    # Builds the URL using the named pattern for the detail view
                    'location': reverse('ads:apm_classification_detail', kwargs={'slug': apm_classification.slug}),

                    # Uses the human-readable classification name (Standard, Moderate, Significant)
                    'name': apm_classification.classification_name,

                    # Flag to indicate if this is a configuration page (usually False for public navigation)
                    'is_config_page': False
                })

            special_features = SpecialFeature.objects.all().order_by('feature_name')

            for feature in special_features:
                special_feature_urls.append({
                    'location': reverse('ads:special_feature_detail', kwargs={'slug': feature.slug}),
                    'name': feature.feature_name,
                    'is_config_page': False
                })

            stability_options = RuntimeStability.objects.all().order_by('stability_name')

            for stability in stability_options:
                try:
                    # Append the structured dictionary for each metric
                    stability_options_urls.append({
                        'location': reverse('ads:stability_detail', kwargs={'slug': stability.slug}),
                        'name': stability_metric.stability_name,
                        'is_config_page': False  # Set to False as it's a detail/listing page
                    })
                except Exception as e:
                    # Optional: Print an error if a URL cannot be reversed
                    print(f"Could not reverse URL for Runtime Stability metric '{metric.stability_name}': {e}")
                    continue

            navigational_quality = NavigationalQuality.objects.all().order_by('quality_name')

            for navigational in navigational_quality:
                try:
                    navigational_quality_urls.append({
                        'location': reverse('ads:navigational_quality_detail', kwargs={'slug': quality.slug}),
                        'name': quality_metric.quality_name,
                        'is_config_page': False
                    })
                except Exception as e:
                    print(f"Could not reverse URL for Navigational Quality metric '{quality_metric.quality_name}': {e}")
                    continue

            network_metrics = NetworkMetric.objects.all().order_by('metric_name')

            for metric in network_metrics:
                    try:
                        # 4. Append the structured dictionary for each metric
                        network_metric_urls.append({
                            'location': reverse('ads:network_metric_detail', kwargs={'slug': metric.slug}),
                            'name': metric.metric_name,
                            'is_config_page': False  # Set to False as it's a detail/listing page
                        })
                    except Exception as e:
                        # Optional: Log or print an error if a URL cannot be reversed
                        print(f"Could not reverse URL for Network Metric '{metric.metric_name}': {e}")
                        continue

            for option in scalability_options:
                    try:
                        # Append the structured dictionary for each scalability option
                        scalability_option_urls.append({
                            'location': reverse('ads:scalability_option_detail', kwargs={'slug': option.slug}),
                            'name': option.option_name,
                            'is_config_page': False  # Set to False as it's a detail/listing page
                        })
                    except Exception as e:
                        # Optional: Log or print an error if a URL cannot be reversed
                        print(f"Could not reverse URL for Scalability Option '{option.option_name}': {e}")
                        continue

        except Exception as e:
            print(f"Error processing User Preferences or Top Categories: {e}")

        if user_preference_urls:
            grouped_sitemap[_("User Preferences")] = user_preference_urls

        if availability_urls:
            # Use the translated group title for consistency
            grouped_sitemap[_("Application Availability")] = availability_urls

        if highlight_stage_urls:
            # Use the translated group title: "Highlight Stage"
            grouped_sitemap[_("Highlight Stage")] = highlight_stage_urls

        if seasonality_urls:
            # Use the translated group title for consistency
            grouped_sitemap[_("Seasonal & Theme Collections")] = seasonality_urls

        if price_range_urls:
            # Group the Price Range URLs under a descriptive, translated title
            grouped_sitemap[_("Price & Quality Ranges")] = price_range_urls

        if text_preference_urls:
            grouped_sitemap[_("Text Preferences")] = text_preference_urls

        if functionality_urls:
            grouped_sitemap[_("Functionality")] = functionality_urls

        if target_audience_urls:
            grouped_sitemap[_("Target Audience")] = target_audience_urls

        if operating_system_urls:
            grouped_sitemap[_("Operating System")] = operating_system_urls

        if computer_component_urls:
            grouped_sitemap[_("Computer Components")] = computer_component_urls

        if device_compatibility_urls:
            grouped_sitemap[_("Compatible Device Type")] = device_compatibility_urls

        if apm_classification_urls:
            grouped_sitemap[_("Performance Classifications")] = apm_classification_urls

        if special_feature_urls:
            grouped_sitemap[_("Product Special Features")] = special_feature_urls

        if stability_options_urls:
            grouped_sitemap[_("Runtime Metrics")] = stability_options_urls

        if navigational_quality_urls:
            grouped_sitemap[_("Product Navigational Quality")] = navigational_quality_urls

        if network_metric_urls:
            grouped_sitemap[group_title] = network_metric_urls

        if scalability_option_urls:
                grouped_sitemap[_("Product Scalability Options")] = scalability_option_urls

        # --- FINAL CONTEXT (Correct location) ---
        context['grouped_sitemap'] = grouped_sitemap
        context['current_language'] = translation.get_language()
        return context


    # --- Helper Method: _group_static_urls ---
    # This method is designed ONLY to group the static pages.
    def _group_static_urls(self, urls, final_sitemap):
        """Helper to group static URLs based on your predefined names."""

        # Group pages logically using translatable strings 'Firm Details',
        grouped_url_names = {
            _("Main Navigation"): ['Home', 'All', 'Browse', 'Cart Detail', 'Order History', 'Statistics'],
            _("Miscellaneous"): ['Statements And Conditions', 'Browser Files', 'Common Terms', 'Confidentiality Terms', 'Software Developer Certificate'],
            _("Engineering & Documentation"): [
                'Feedback Form', 'Web Form Assertion', 'Coding Variations',
                'Microservices Peculiarities', 'Programming Features', 'Developer Features',
                'Coding Requirements', 'Programs Programming', 'Components Specification'
            ],
            _("Booking & Services"): [
    #{'location': '/appointment/request/1/', 'title': _('Test Booking Request')},
                'appointment_request',
                'appointment_root',         # Un-namespaced name
                '/appointment/',            # Resolved URL Path
                'ads:appointment_root',     # <--- ADD THIS FULL NAMESPACED NAME
                ],
             #appointment_request
            _("Checkout Flow"): ['Checkout Form', 'Payment Form', 'Order Complete'],
            _("Data & Visualization"): [
                'Chart View',
                'Chart Combined View',
                'Chart Animation View',
                'Table Interface',
                'Ajax Table Interface',
                "About Soft"
                ],

        }

        # Build the final grouped sitemap dictionary by matching URL names
        for group, names in grouped_url_names.items():
            # Filter the input 'urls' list based on the group names
            urls_in_group = [url for url in urls if url['name'] in names]

            if urls_in_group:
                # Add the static group to the dictionary passed from get_context_data
                final_sitemap[group] = urls_in_group


    # --- 3. Language Switch at the View Level (Kept for completeness) ---
    def get(self, request, *args, **kwargs):
        # NOTE: This part is for language switching, not directly for sitemap content
        lang_code = request.GET.get('lang_code')

        if lang_code and lang_code in [c[0] for c in settings.LANGUAGES]:
            translation.activate(lang_code)
            request.session[translation.LANGUAGE_SESSION_KEY] = lang_code
            next_url = request.GET.get('next', reverse('ads:sitemap'))
            response = redirect(next_url)
            response.set_cookie(settings.LANGUAGE_COOKIE_NAME, lang_code)
            return response

        return super().get(request, *args, **kwargs)

class CookiesAgreementView(TemplateView):
    def get(self, request, *args, **kwargs):
        # Check if a language change has been requested in the URL
        lang_code = request.GET.get('lang_code')
        if lang_code:
            translation.activate(lang_code)
            request.session[translation.LANGUAGE_SESSION_KEY] = lang_code
            response = redirect(request.GET.get('next', '/'))  # Redirect after language change
            return response

        # Get the current language from the request
        lang = translation.get_language()

        # Choose the correct template based on the active language
        #if lang == 'en':
        #    self.template_name = 'ads/ad_detail_en.html'
        #else:
        #    self.template_name = 'ads/ad_detail_uk.html'

        if lang == 'en':
            self.template_name = 'ads/browser_files_en.html'
        elif lang == 'uk':
            self.template_name = 'ads/browser_files_uk.html'
        elif lang == 'es':
            self.template_name = 'ads/browser_filess_es.html'
        elif lang == 'pt':
            self.template_name = 'ads/browser_files_pt.html'
        elif lang == 'de':
            self.template_name = 'ads/browser_files_de.html'
        elif lang == 'ar':
            self.template_name = 'ads/browser_files_ar.html'
        else:
            self.template_name = 'ads/browser_files_en.html'

        return super().get(request, *args, **kwargs)


class CookiesTermsView(TemplateView):
    def get(self, request, *args, **kwargs):
        # Check if a language change has been requested in the URL
        lang_code = request.GET.get('lang_code')
        if lang_code:
            translation.activate(lang_code)
            request.session[translation.LANGUAGE_SESSION_KEY] = lang_code
            response = redirect(request.GET.get('next', '/'))  # Redirect after language change
            return response

        # Get the current language from the request
        lang = translation.get_language()

        if lang == 'en':
            self.template_name = 'ads/statistics_en.html'
        elif lang == 'uk':
            self.template_name = 'ads/statistics_uk.html'
        elif lang == 'es':
            self.template_name = 'ads/statistics_es.html'
        elif lang == 'pt':
            self.template_name = 'ads/statistics_pt.html'
        elif lang == 'de':
            self.template_name = 'ads/statistics_de.html'
        elif lang == 'ar':
           self.template_name = 'ads/statistics_ar.html'
        else:
            self.template_name = 'ads/statistics_en.html'

        return super().get(request, *args, **kwargs)
        #return render(request, template_name)


def map_view(request):
    # Default to Los Angeles, California, USA
    default_lat, default_lng = 34.0522, -118.2437
    return render(request, 'ad_details-{current_language}.html', {
        'default_lat': default_lat,
        'default_lng': default_lng,
    })

def geocode(request):
    address = request.GET.get('address', '')
    response = requests.get(
        f'https://nominatim.openstreetmap.org/search?format=json&q={address}'
    )
    return JsonResponse(response.json(), safe=False)






class CartDetailView(TemplateView):
    def get(self, request, *args, **kwargs):
        # Check if a language change has been requested in the URL
        lang_code = request.GET.get('lang_code')
        if lang_code:
            translation.activate(lang_code)
            request.session[translation.LANGUAGE_SESSION_KEY] = lang_code
            response = redirect(request.GET.get('next', '/'))  # Redirect after language change
            return response

        # Get the current language from the request
        lang = translation.get_language()

        # Choose the correct template based on the active language
        #if lang == 'en':
        #    self.template_name = 'ads/ad_detail_en.html'
        #else:
        #    self.template_name = 'ads/ad_detail_uk.html'

        if lang == 'en':
            self.template_name = 'ads/cart/cart_detail.html'
        elif lang == 'uk':
            self.template_name = 'ads/cart/cart_detail.html'
        else:
            self.template_name = 'ads/cart/cart_detail.html'

        return super().get(request, *args, **kwargs)

class MiniCartDetailView(TemplateView):
    def get(self, request, *args, **kwargs):
        # Check if a language change has been requested in the URL
        lang_code = request.GET.get('lang_code')
        if lang_code:
            translation.activate(lang_code)
            request.session[translation.LANGUAGE_SESSION_KEY] = lang_code
            response = redirect(request.GET.get('next', '/'))  # Redirect after language change
            return response

        # Get the current language from the request
        lang = translation.get_language()

        # Choose the correct template based on the active language
        #if lang == 'en':
        #    self.template_name = 'ads/ad_detail_en.html'
        #else:
        #    self.template_name = 'ads/ad_detail_uk.html'

        if lang == 'en':
            self.template_name = 'ads/cart/mini_cart_content.html'
        elif lang == 'uk':
            self.template_name = 'ads/cart/mini_cart_content.html'
        else:
            self.template_name = 'ads/cart/mini_cart_content.html'

        return super().get(request, *args, **kwargs)

# Helper function to get the current cart from the session
def get_cart(request):
    """Initializes or retrieves the cart from the session."""
    if 'cart' not in request.session:
        request.session['cart'] = {}
    return request.session['cart']

# Helper function to calculate the total price
def calculate_cart_total(request): # UPDATE: Function now takes 'request' to get coupon data
    """Calculates the total price for all items in the cart and applies a session discount."""
    cart = get_cart(request)
    total = Decimal(0)
    for slug, item in cart.items():
        try:
            # Item prices should be stored as strings in the session for precision
            price = Decimal(item.get('price', '0.00'))
            quantity = int(item.get('quantity', 0))
            total += price * quantity
        except (TypeError, ValueError):
            continue

    # ------------------ COUPON/DISCOUNT LOGIC --------------------
    # Retrieve discount amount from session (stored as string)
    discount_amount_str = request.session.get('coupon_discount', '0.00')
    try:
        discount_amount = Decimal(discount_amount_str)
    except (TypeError, ValueError):
        discount_amount = Decimal('0.00')

    final_total = total - discount_amount
    if final_total < 0:
        final_total = Decimal('0.00')
    # -------------------------------------------------------------

    return final_total.quantize(Decimal('0.01'))

@method_decorator(csrf_exempt, name='dispatch') # Use csrf_exempt for simple AJAX/API endpoints if needed, but CSRF tokens are safer!
class CartView(TemplateView):
    """Displays the main cart page."""
    template_name = 'ads/cart/cart_detail.html'

    def get_context_data(self, **kwargs):
        context = super().get_context_data(**kwargs)
        cart = get_cart(self.request)
        context['cart'] = cart
        context['cart_total'] = calculate_cart_total(self.request)
        return context

@require_POST
def add_to_cart(request, slug):
    """
    Adds an item to the cart or updates its quantity.
    Expected AJAX call.
    """
    try:
        ad = get_object_or_404(Ad, slug=slug)
    except:
        return JsonResponse({'success': False, 'message': 'Ad not found'}, status=404)

    cart = get_cart(request)

    try:
        quantity_to_add = int(request.POST.get('quantity', 1))
        if quantity_to_add <= 0:
            return JsonResponse({'success': False, 'message': 'Quantity must be positive'}, status=400)
    except ValueError:
        return JsonResponse({'success': False, 'message': 'Invalid quantity'}, status=400)

    # Use Decimal for price and store as a string in the session for precision
    item_price_decimal = Decimal(ad.price) if ad.price is not None else Decimal('0.00')

    # Calculate the new total quantity
    current_quantity = cart.get(slug, {}).get('quantity', 0)
    new_quantity = current_quantity + quantity_to_add

    item_data = {
        'title': ad.title,
        # Store price as a string
        'price': str(item_price_decimal.quantize(Decimal('0.01'))),
        'quantity': new_quantity,
        'image_url': ad.images.first().image.url if ad.images.first() else '/static/ad_placeholder.jpg'
    }

    cart[slug] = item_data

    request.session.modified = True
    cart_total = calculate_cart_total(request) # Calculate total using Decimal

    return JsonResponse({
        'success': True,
        'message': f'Added {quantity_to_add} x {ad.title} to cart.',
        'item_count': len(cart),
        'cart_total': f"${cart_total}", # Format for display
        'cart_item_quantity': new_quantity,
        'mini_cart_html': render_mini_cart(request)
    })

@require_POST
def remove_from_cart(request, slug):
    """Removes a specific item from the cart."""
    cart = get_cart(request)
    if slug in cart:
        del cart[slug]
        request.session.modified = True
        message = f"Removed item from cart."
    else:
        message = f"Item not found in cart."

    return JsonResponse({
        'success': True,
        'message': message,
        'item_count': len(cart),
        'cart_total': calculate_cart_total(request),
        'mini_cart_html': render_mini_cart(request)
    })

@require_POST
def update_cart_quantity(request, slug):
    """Updates the quantity of an item in the cart, returning item subtotal."""
    cart = get_cart(request)

    try:
        new_quantity = int(request.POST.get('quantity', 0))
    except ValueError:
        return JsonResponse({'success': False, 'message': 'Invalid quantity'}, status=400)

    if slug in cart:
        if new_quantity > 0:
            cart[slug]['quantity'] = new_quantity
            message = f"Updated quantity for {cart[slug]['title']} to {new_quantity}."
        else:
            # If quantity is 0 or less, remove the item
            del cart[slug]
            message = f"Removed item from cart."

        request.session.modified = True

        cart_total = calculate_cart_total(request)

        # Recalculate item subtotal
        item_subtotal = Decimal('0.00')
        if slug in cart:
            item_price = Decimal(cart[slug].get('price', '0.00'))
            item_subtotal = (item_price * new_quantity).quantize(Decimal('0.01'))


        return JsonResponse({
            'success': True,
            'message': message,
            'item_count': len(cart),
            'cart_total': f"${cart_total}",
            'item_subtotal': f"${item_subtotal}", # ADDED: Crucial for JS update
            'cart_item_quantity': cart.get(slug, {}).get('quantity', 0),
            'mini_cart_html': render_mini_cart(request)
        })
    else:
        return JsonResponse({'success': False, 'message': 'Item not in cart'}, status=404)

# ====================================================================
# AJAX CART ENDPOINTS
# ====================================================================

@require_POST
def update_cart_item(request):
    """
    Updates the quantity of a single item in the cart via AJAX.
    Used by plus/minus buttons.
    """
    cart = get_cart(request)
    slug = request.POST.get('slug')

    try:
        # Ensure quantity is a non-negative integer
        new_quantity = max(0, int(request.POST.get('quantity', 0)))
    except (ValueError, TypeError):
        return JsonResponse({'success': False, 'error': 'Invalid quantity.'}, status=400)

    if slug and slug in cart:
        # If quantity is 0, remove the item
        if new_quantity == 0:
            del cart[slug]
            message = "Item removed from cart."
            item_subtotal = '0.00' # Item is gone
        else:
            cart[slug]['quantity'] = new_quantity
            message = "Quantity updated."

            # Recalculate item subtotal
            item_price = Decimal(cart[slug].get('price', '0.00'))
            item_subtotal = (item_price * new_quantity).quantize(Decimal('0.01'))
            item_subtotal = f"${item_subtotal}"

        request.session.modified = True

        cart_total = calculate_cart_total(request)

        return JsonResponse({
            'success': True,
            'message': message,
            'slug': slug,
            'quantity': cart.get(slug, {}).get('quantity', 0),
            'cart_total': f"${cart_total}",
            'item_subtotal': item_subtotal, # Returns formatted string
            'item_count': len(cart),
            'mini_cart_html': render_mini_cart(request)
        })

    return JsonResponse({'success': False, 'error': 'Item not found in cart.'}, status=404)


@require_POST
def remove_cart_item(request):
    """Removes an item completely from the cart via AJAX."""
    cart = get_cart(request)
    slug = request.POST.get('slug')

    if slug and slug in cart:
        del cart[slug]
        request.session.modified = True

        cart_total = calculate_cart_total(request)

        return JsonResponse({
            'success': True,
            'message': "Item removed.",
            'cart_total': f"${cart_total}",
            'item_count': len(cart),
            'mini_cart_html': render_mini_cart(request)
        })

    return JsonResponse({'success': False, 'error': 'Item not found or slug missing.'}, status=404)


@require_POST
def apply_coupon(request):
    """Handles coupon application (Mock implementation)."""

    coupon_code = request.POST.get('code', '').strip().upper()
    cart = get_cart(request)

    # --- Mock Coupon Logic (You must replace this with real model lookups) ---
    discount_rate = Decimal('0.00')
    error = None

    if coupon_code == 'SAVE10':
        discount_rate = Decimal('0.10') # 10% off
    elif coupon_code == 'FREESHIP':
        # Add logic for free shipping if applicable (may not affect total cost)
        pass
    else:
        error = "Invalid or expired coupon code."

    if error:
        return JsonResponse({'success': False, 'error': error}, status=400)

    # Apply Discount
    cart_total_before = calculate_cart_total(cart)
    discount_amount = (cart_total_before * discount_rate).quantize(Decimal('0.01'))
    final_total = (cart_total_before - discount_amount).quantize(Decimal('0.01'))

    # Store coupon data in session (important for checkout)
    request.session['coupon_code'] = coupon_code
    request.session['coupon_discount'] = str(discount_amount) # Store as string
    request.session.modified = True

    return JsonResponse({
        'success': True,
        'message': f"Coupon {coupon_code} applied!",
        'discount_amount': f"${discount_amount}",
        'cart_total': f"${final_total}",
        'item_count': len(cart),
        'mini_cart_html': render_mini_cart(request)
    })




# --- Mini-Cart Preview Feature ---
#from django.template.loader import render_to_string

# Helper function to render the mini-cart (Needs update to pass request)
def render_mini_cart(request): # UPDATE: Function now takes 'request'
    """Renders the mini-cart HTML snippet for AJAX updates."""
    cart = get_cart(request)
    context = {
        'cart': cart,
        'cart_total': calculate_cart_total(request), # PASS REQUEST to get discounted total
        'item_count': len(cart),
        # Pass coupon info for display if needed
        'coupon_code': request.session.get('coupon_code'),
        'coupon_discount': request.session.get('coupon_discount'),
    }
    return render_to_string('ads/cart/mini_cart_content.html', context, request=request)


class MiniCartView(View):
    """Endpoint for initial mini-cart load, if needed."""
    def get(self, request):
        return JsonResponse({
            'mini_cart_html': render_mini_cart(request),
            'item_count': len(get_cart(request))
        })




class CheckoutForm(forms.Form):
    # A simple form to collect user data
    first_name = forms.CharField(max_length=50)
    last_name = forms.CharField(max_length=50)
    email = forms.EmailField()
    address = forms.CharField(widget=forms.Textarea)
    # Add more fields (e.g., phone, city, zip, etc.)

class CheckoutView(FormView):
    template_name = 'ads/checkout/checkout_form.html'
    form_class = CheckoutForm
    success_url = '/checkout/payment_form.html' # success_url = '/checkout/payment/' Next step in the process

# added def get method
# 1. Use the 'get' method for logic that results in a redirect
    def get(self, request, *args, **kwargs):
        cart = get_cart(request)

        # Check if the cart is empty and redirect immediately if it is.
        # This returns an HttpResponseRedirect object directly, bypassing the
        # template rendering process, which fixes the TypeError.
        if not cart:
            return redirect(reverse('ads:cart_detail'))

        # If the cart is not empty, call the parent's get method to proceed with FormView logic
        return super().get(request, *args, **kwargs)

    def get_context_data(self, **kwargs):
        context = super().get_context_data(**kwargs)
        cart = get_cart(self.request)

        # Prevent checkout if cart is empty
        if not cart:
            return redirect('ads:cart_detail')

        context['cart'] = cart
        context['cart_total'] = calculate_cart_total(self.request)
        return context

    def form_valid(self, form):
        cart = get_cart(self.request)

        # 1. Create the Order object in the database
        order = Order.objects.create(
            user=self.request.user if self.request.user.is_authenticated else None,
            first_name=form.cleaned_data['first_name'],
            last_name=form.cleaned_data['last_name'],
            email=form.cleaned_data['email'],
            address=form.cleaned_data['address'],
            total_cost=calculate_cart_total(self.request)
        )

        # 2. Create OrderItem objects from the session cart
        for slug, item in cart.items():
            OrderItem.objects.create(
                order=order,
                product_title=item['title'],
                price=item['price'],
                quantity=item['quantity']
            )

        # 3. Clear the session cart (CRITICAL STEP)
        del self.request.session['cart']
        self.request.session.modified = True

        # Store the order ID in the session to use in the payment step
        self.request.session['order_id'] = order.id

        return super().form_valid(form)


# ====================================================================
# STEP 2: PAYMENT VIEW
# This is defined as a standard function-based view (FBV)
# because your urls.py expects a function/callable for 'payment_process'.
# ====================================================================

def payment_process(request):
    """
    Handles payment processing. It should retrieve the Order created in the
    previous step and display a payment gateway form.
    """
    # 1. Retrieve the order ID from the session
    order_id = request.session.get('order_id')

    # Safety check: If no order ID, go back to the cart
    if not order_id:
        return redirect(reverse('ads:cart_detail'))

    # 2. Retrieve the Order object from the database
    order = get_object_or_404(Order, id=order_id)

    # 3. Handle GET request (Display the payment form)
    if request.method == 'GET':
        # In a real application, you would create and pass a Stripe or PayPal form here.
        # e.g., payment_form = StripeForm(initial={'amount': order.total_cost})

        return render(request, 'ads/checkout/payment_form.html', {
            'order': order,
            'total_cost': order.total_cost,
            # 'payment_form': payment_form, # Pass the actual payment form
        })

    # 4. Handle POST request (Process the payment)
    # This is where the payment gateway confirms the charge.
    # The actual implementation depends heavily on the payment provider (Stripe, PayPal, etc.)
    if request.method == 'POST':
        # Placeholder for actual payment logic (e.g., Stripe API call)
        # if payment_successful:
        #    order.paid = True
        #    order.save()
        #    del request.session['order_id'] # Clear the order ID from session
        #    return redirect(reverse('ads:order_success', args=[order.id]))
        # else:
        #    return render(request, 'ads/checkout/payment_form.html', {'error': 'Payment failed'})

        # Temporary simple success redirect for now
        # Mark as paid (since there is no real gateway)
        order.paid = True
        order.save()
        del request.session['order_id']
        # You will need to create a new URL and View for the 'order_complete' step.
        return redirect(reverse('ads:order_complete', kwargs={'pk': order.pk}))

class PaymentFormView(TemplateView):
    def get(self, request, *args, **kwargs):
        # Check if a language change has been requested in the URL
        lang_code = request.GET.get('lang_code')
        if lang_code:
            translation.activate(lang_code)
            request.session[translation.LANGUAGE_SESSION_KEY] = lang_code
            response = redirect(request.GET.get('next', '/'))  # Redirect after language change
            return response

        # Get the current language from the request
        lang = translation.get_language()

        if lang == 'en':
            self.template_name = 'ads/checkout/payment_form.html'
        elif lang == 'uk':
            self.template_name = 'ads/checkout/payment_form.html'
        else:
            self.template_name = 'ads/checkout/payment_form.html'

        return super().get(request, *args, **kwargs)


class OrderCompleteView(TemplateView):
    def get(self, request, *args, **kwargs):
        # Check if a language change has been requested in the URL
        lang_code = request.GET.get('lang_code')
        if lang_code:
            translation.activate(lang_code)
            request.session[translation.LANGUAGE_SESSION_KEY] = lang_code
            response = redirect(request.GET.get('next', '/'))  # Redirect after language change
            return response

        # Get the current language from the request
        lang = translation.get_language()

        if lang == 'en':
            self.template_name = 'ads/checkout/order_complete.html'
        elif lang == 'uk':
            self.template_name = 'ads/checkout/order_complete.html'
        else:
            self.template_name = 'ads/checkout/order_complete.html'

        return super().get(request, *args, **kwargs)


from django.contrib.auth.decorators import login_required
"""
# Option B: Class-based View (More powerful, good for pagination)
class OrderHistoryView(LoginRequiredMixin, ListView):
     model = Order
     template_name = 'ads/checkout/order_history.html'
     context_object_name = 'orders' # The variable name to use in the template

     def get_queryset(self):
         # Filter the queryset to only include orders for the current user
         return Order.objects.filter(user=self.request.user).select_related('user')

"""
"""
class CheckoutView(TemplateView):
    def get(self, request, *args, **kwargs):
        # Check if a language change has been requested in the URL
        lang_code = request.GET.get('lang_code')
        if lang_code:
            translation.activate(lang_code)
            request.session[translation.LANGUAGE_SESSION_KEY] = lang_code
            response = redirect(request.GET.get('next', '/'))  # Redirect after language change
            return response

        # Get the current language from the request
        lang = translation.get_language()

        if lang == 'en':
            self.template_name = 'ads/checkout/checkout_form.html'
        elif lang == 'uk':
            self.template_name = 'ads/checkout/checkout_form.html'
        else:
            self.template_name = 'ads/checkout/checkout_form.html'

        return super().get(request, *args, **kwargs)
"""

class OrderHistoryView(TemplateView):
    def get(self, request, *args, **kwargs):
        # Check if a language change has been requested in the URL
        lang_code = request.GET.get('lang_code')
        if lang_code:
            translation.activate(lang_code)
            request.session[translation.LANGUAGE_SESSION_KEY] = lang_code
            response = redirect(request.GET.get('next', '/'))  # Redirect after language change
            return response

        # Get the current language from the request
        lang = translation.get_language()

        if lang == 'en':
            self.template_name = 'ads/checkout/order_history.html'
        elif lang == 'uk':
            self.template_name = 'ads/checkout/order_history.html'
        else:
            self.template_name = 'ads/checkout/order_history.html'

        return super().get(request, *args, **kwargs)

#from django.contrib.auth.decorators import login_required
#from django.http import Http404

@login_required
def order_detail(request, pk):
    """Displays the items and details for a specific order."""

    # 1. Fetch the order
    order = get_object_or_404(Order, pk=pk)

    # 2. Security Check: Ensure the logged-in user owns this order
    if order.user != request.user:
        raise Http404("You do not have permission to view this order.")

    # 3. Fetch related items (assuming OrderItem has a ForeignKey to Order)
    order_items = OrderItem.objects.filter(order=order)

    context = {
        'order': order,
        'order_items': order_items,
        'page_title': f'Order #{order.id} Details',
    }
    return render(request, 'ads/checkout/order_detail.html', context)

from django.views.generic import DetailView
from django.core.paginator import Paginator, EmptyPage, PageNotAnInteger
from django.utils import translation

class CategoryDetailView(DetailView):
    # DetailView automatically uses the 'slug' from the URL to query the model
    model = Category

    # 2. Use a dynamic template name to simplify template selection
    # Use a format string placeholder for the language code
    # Example: 'ads/category_detail_en.html'
    template_name_base = "ads/category_detail_{}.html"

    # Define the context variable name for the category object
    # This makes the object available as 'category' in the template
    context_object_name = 'category'

    # The slug field name is 'slug' by default, but it's good to be explicit
    slug_url_kwarg = 'slug'

    paginate_by = 2

    def get_template_names(self):
        """Overrides the template name based on the active language."""
        lang = translation.get_language()

        # Build the template name, falling back to 'en' if the language is unknown
        if lang not in ['en', 'uk', 'es', 'pt', 'de', 'ar']:
             lang = 'en'

        return [self.template_name_base.format(lang)]

    def get_context_data(self, **kwargs):
        """
        Adds the list of related Ads (ad_list) to the template context.
        The category object is already available as self.object (or context['category']).
        """
        context = super().get_context_data(**kwargs)

        # 3. Fetch related Ads using the reverse ForeignKey relation (ad_set)
        # Use .prefetch_related('media') if Ad has a media field, or remove it.
        # This assumes your Ad model has a ForeignKey to Category.
        context['ad_list'] = self.object.ad_set.all().order_by('-created_at')

        #return context

        # 2. Set up Paginator
        ad_list_queryset = self.object.ad_set.all().order_by('-created_at')
        paginator = Paginator(ad_list_queryset, self.paginate_by)

        # 3. Get the page number from the URL query string
        page_number = self.request.GET.get('page')

        try:
            # Get the requested Page object
            page_obj = paginator.get_page(page_number)
        except PageNotAnInteger:
            # If page is not an integer, deliver first page.
            page_obj = paginator.page(1)
        except EmptyPage:
            # If page is out of range, deliver last page of results.
            page_obj = paginator.page(paginator.num_pages)

        # 4. Add the necessary objects to the context

        # a) The paginated list of items for the template loop
        # The template should now loop over 'ad_list' which is ONLY the items for the current page
        context['ad_list'] = page_obj.object_list

        # b) The Page object itself (containing previous/next/page_range data)
        # This is required for your 'ads/pagination.html' template
        context['page_obj'] = page_obj

        # 5. Correct the ad_list|length in the template header:
        # If your template has '({{ ad_list|length }} found)', this number is only the current page count.
        # It should show the total count:
        context['ad_total_count'] = ad_list_queryset.count()
        # You will need to update your template to use 'ad_total_count' for the total number.

        return context

class FavoriteAdListView(ListView):
    model = Ad
    template_name = 'ads/favorites.html'

    def get_queryset(self):
        user = self.request.user
        if user.is_authenticated:
            # Use the reverse relationship of the Fav model to filter Ads
            # Django automatically creates a reverse manager named 'fav_set'
            # if you don't set related_name on the ForeignKey in the Fav model.
            return Ad.objects.filter(fav__user=user)
        return Ad.objects.none() # Return an empty queryset if not logged in

class UserPreferencesListView(LoginRequiredMixin, TemplateView):
    """
    Handles the display of the user's category preferences configuration page.
    This view is generally static and requires the user to be logged in.
    """
    # Use a dynamic template name to simplify template selection
    # Example: 'ads/user_preferences_list_en.html'
    template_name_base = "ads/user_preferences_{}.html"

    def get_template_names(self):
        """Overrides the template name based on the active language."""
        lang = translation.get_language()

        # Build the template name, falling back to 'en' if the language is unknown
        # Match your existing list of supported languages
        if lang not in ['en', 'uk', 'es', 'pt', 'de', 'ar']:
            lang = 'en'

        return [self.template_name_base.format(lang)]

    def get_context_data(self, **kwargs):
        """
        Adds necessary data (e.g., current preferences, available categories)
        to the template context.
        """
        context = super().get_context_data(**kwargs)

        # The user is guaranteed to be authenticated due to LoginRequiredMixin
        user = self.request.user

        # 1. Fetch all available categories, sorted by name
        context['all_categories'] = Category.objects.all().order_by('name')

        # 2. Fetch the current user's category preferences
        # Note: In the template, you'll need a custom filter (e.g., 'get_preference')
        # to efficiently check if a given category is in this queryset.
        context['user_preferences'] = UserCategoryPreference.objects.filter(user=user)

        # Example: Fetch the current user's preferences
        # This assumes UserCategoryPreference has a ForeignKey to the User model
        #if self.request.user.is_authenticated:
            # You would replace this with your actual preference fetching logic
            # Example: context['preferences'] = UserCategoryPreference.objects.filter(user=self.request.user)
            # Example: context['available_categories'] = Category.objects.all()
        #    pass # Keep it empty if the page logic is purely handled in the template/JavaScript


        return context

class PopularityDetailView(DetailView):
    # Use the Popularity model
    model = Popularity

    # Use a dynamic template name, similar to your Category view
    template_name_base = "ads/popularity_detail_{}.html"

    # Define the context variable name for the popularity object
    context_object_name = 'popularity'

    # The slug field name
    slug_url_kwarg = 'slug'

    paginate_by = 3

    def get_template_names(self):
        """Overrides the template name based on the active language."""
        from django.utils import translation # Ensure translation is imported

        lang = translation.get_language()

        # Build the template name, falling back to 'en' if the language is unknown
        if lang not in ['en', 'uk', 'es', 'pt', 'de', 'ar']:
            lang = 'en'

        return [self.template_name_base.format(lang)]

    def get_context_data(self, **kwargs):
        context = super().get_context_data(**kwargs)
        popularity_obj = self.object

        # Base queryset: Ads linked to the current Popularity object
        product_list_queryset = popularity_obj.popular_ad_set.all()
        '''
        # --- Logic to apply specific ordering/limits based on the popularity type ---
        popularity_slug = popularity_obj.slug

        if popularity_slug == 'bestsellers':
            # Ordering by existing field
            product_list = product_list_queryset.order_by('-active_customer_count')

        elif popularity_slug == 'new-arrivals':
            # Ordering by creation date with a limit
            product_list = product_list_queryset.order_by('-created_at')

        else:
            # Default ordering for other slugs
            product_list = product_list_queryset.order_by('-created_at')

        # Attach the final list to the context, prefetching media for performance
        context['product_list'] = product_list.prefetch_related('images', 'videos')
        '''
        #return context

        # --- FIX: Define the final_queryset with a default value ---
        final_queryset = product_list_queryset.order_by('-created_at')

        popularity_slug = popularity_obj.slug

        if popularity_slug == 'bestsellers':
            # Override default ordering for bestsellers
            final_queryset = product_list_queryset.order_by('-active_customer_count', '-created_at')

        # Note: If popularity_slug is 'new-arrivals', it uses the default ordering set above.
        # You can keep the 'elif' block if you want to be explicit, but it's not strictly necessary.

        # 3. PAGINATION LOGIC (using the guaranteed final_queryset)
        paginator = Paginator(final_queryset, self.paginate_by)
        page_number = self.request.GET.get('page')

        try:
            page_obj = paginator.get_page(page_number)
        except PageNotAnInteger:
            page_obj = paginator.page(1)
        except EmptyPage:
            page_obj = paginator.page(paginator.num_pages)

        # 4. ADD CONTEXT VARIABLES

        # The list of products for the loop (only current page items)
        # Prefetching media for the items on the current page for performance
        context['product_list'] = page_obj.object_list

        # The Page object itself (Crucial for the pagination template)
        context['page_obj'] = page_obj

        # The total count
        context['product_total_count'] = final_queryset.count()


        # The popularity object
        context['popularity'] = popularity_obj

        return context

class AvailabilityDetailView(DetailView):
    # Use the Availability model
    model = Availability

    # Use a dynamic template name, following your existing pattern
    template_name_base = "ads/availability_detail_{}.html"

    # Define the context variable name for the availability object
    context_object_name = 'availability_status'

    # The slug field name in the URL
    slug_url_kwarg = 'slug'

    def get_template_names(self):
        """Overrides the template name based on the active language."""
        # Ensure translation is imported at the top of the file
        lang = translation.get_language()

        # Build the template name, falling back to 'en'
        if lang not in ['en', 'uk', 'es', 'pt', 'de', 'ar']:
            lang = 'en'

        return [self.template_name_base.format(lang)]

    def get_context_data(self, **kwargs):
        context = super().get_context_data(**kwargs)
        availability_obj = self.object # This is the Availability object (e.g., 'Available')

        # Base queryset: Ads linked to the current Availability object
        # The related_name defined in your Ad model is 'ads'
        product_list_queryset = availability_obj.ads.all()

        # For Availability, we usually just order by newest first
        # since the filtering is done by the slug/status itself.
        product_list = product_list_queryset.order_by('-created_at')

        # Attach the final list to the context, prefetching media for performance
        context['product_list'] = product_list.prefetch_related('images', 'videos')

        # Add all availability statuses to the context for navigation
        context['availability_list'] = Availability.objects.all()

        return context

class HighlightStageDetailView(DetailView):
    """
    A DetailView to show a list of content (Ads/Products) associated
    with a specific Highlight Stage (e.g., New Released, Beta).
    """
    # Use the HighlightStage model
    model = HighlightStage

    # Use a dynamic template name, following your existing pattern
    template_name_base = "ads/highlight_stage_detail_{}.html"

    # Define the context variable name for the HighlightStage object
    context_object_name = 'highlight_stage'

    # The slug field name in the URL
    slug_url_kwarg = 'slug'

    def get_template_names(self):
        """Overrides the template name based on the active language."""
        # Ensure translation is imported (already imported above)
        lang = translation.get_language()

        # Build the template name, falling back to 'en'
        # Add or remove languages as needed based on your project's configuration
        if lang not in ['en', 'uk', 'es', 'pt', 'de', 'ar']:
            lang = 'en'

        return [self.template_name_base.format(lang)]

    def get_context_data(self, **kwargs):
        context = super().get_context_data(**kwargs)
        stage_obj = self.object # This is the HighlightStage object (e.g., 'Stable')

        # Base queryset: Ads linked to the current HighlightStage object
        # NOTE: This requires the related_name 'highlighted_ads' on the ForeignKey field in the Ad model.
        # If your content model is called 'Product', change 'highlighted_ads' to 'highlighted_products'
        # based on the related_name you defined.
        product_list_queryset = stage_obj.highlighted_ads.all()

        # --- Logic to apply specific ordering/limits based on the Highlight Stage type ---
        stage_slug = stage_obj.slug

        if stage_slug == 'new-released':
            # Order by creation date (newest first)
            product_list = product_list_queryset.order_by('-created_at')

        elif stage_slug == 'updated':
            # Order by last update date (newest update first)
            # Assumes your Ad/Product model has an 'updated_at' field
            product_list = product_list_queryset.order_by('-updated_at')

        elif stage_slug == 'beta':
            # Maybe prioritize by a specific beta-related metric, or just newest
            product_list = product_list_queryset.order_by('-created_at')

        elif stage_slug == 'stable':
             # Maybe order by a general popularity or rating metric
            product_list = product_list_queryset.order_by('-rating', '-created_at')

        else:
            # Default ordering for other slugs
            product_list = product_list_queryset.order_by('-created_at')

        # Attach the final list to the context, prefetching media for performance
        # Assumes your Ad/Product model has 'images' and 'videos' related managers
        context['product_list'] = product_list.prefetch_related('images', 'videos')

        # Add all active highlight stages to the context for navigation
        context['highlight_stage_list'] = HighlightStage.objects.filter(is_active=True).order_by('stage_name')

        return context

from .filters import AdFilter

class SeasonalityDetailView(DetailView):
    """
    A DetailView to show a list of content (Ads/Products) associated
    with a specific Seasonality type (e.g., Demi-Saison, Limited Editions).
    """
    # Use the Seasonality model
    model = Seasonality

    # Use a dynamic template name, following your existing pattern
    template_name_base = "ads/seasonality_detail_{}.html"

    # Define the context variable name for the Seasonality object
    context_object_name = 'seasonality_type'

    # The slug field name in the URL
    slug_url_kwarg = 'slug'

    def get_template_names(self):
        """Overrides the template name based on the active language."""
        # Ensure translation is imported at the top of the file
        lang = translation.get_language()

        # Build the template name, falling back to 'en'
        # Add or remove languages as needed based on your project's configuration
        if lang not in ['en', 'uk', 'es', 'pt', 'de', 'ar']:
            lang = 'en'

        return [self.template_name_base.format(lang)]

    def get_context_data(self, **kwargs):
        context = super().get_context_data(**kwargs)
        seasonality_obj = self.object # This is the Seasonality object

        # Base queryset: Ads linked to the current Seasonality object
        # NOTE: This requires a related_name (e.g., 'seasonal_ads') on the
        # ForeignKey/ManyToManyField from Ad/Product model to Seasonality model.
        # This line assumes the M2M field is now defined on the Ad model with related_name='seasonal_ads'
        product_list_queryset = seasonality_obj.products.all()
        #filter edit 1
        #if not self.request.GET.get('ordering'):
        #   product_list_queryset = product_list_queryset.order_by('-updated_at') # Use '-updated' or '-created_at'

        # Instantiate the filter with the current GET request data and the queryset
        # The self.request.GET contains the 'ordering' parameter
        f = AdFilter(self.request.GET, queryset=product_list_queryset)

        context['filter'] = f
        #context['product_list'] = product_list.prefetch_related('images', 'videos')
        context['product_list'] = f.qs.prefetch_related('images', 'videos')
        # The filtered/sorted queryset is available as f.qs
        #product_list = f.qs.prefetch_related('images', 'videos')

        current_filters = {}
        # The ordering field's name is 'order_by_field' from the FilterSet
        excluded_keys = ['order_by_field', 'page']

        for key, values in self.request.GET.lists():
            if key not in excluded_keys:
                current_filters[key] = values

        context['current_filters'] = current_filters
        # --- Logic to apply specific ordering/limits based on the seasonality type ---
        seasonality_slug = seasonality_obj.slug

        product_list = product_list_queryset.order_by('-created_at')

        # Add all seasonality types to the context for navigation
        context['seasonality_list'] = Seasonality.objects.all().order_by('name')

        return context
        #return queryset.prefetch_related('seasonality')


class PriceRangeFilterView(DetailView):
    # Use the PriceRange model
    model = PriceRange

    # Use a dynamic template name, following your existing pattern
    # Example template: ads/price_range_detail_en.html
    template_name_base = "ads/price_range_detail_{}.html"

    # Define the context variable name for the price range object (e.g., 'lite')
    context_object_name = 'price_range'

    # The slug field name in the URL (price-range/<slug:price_slug>/)
    slug_url_kwarg = 'slug'

    def get_template_names(self):
        """Overrides the template name based on the active language."""
        lang = translation.get_language()

        # Build the template name, falling back to 'en'
        # You should include all supported languages here if necessary
        if lang not in ['en', 'uk', 'es', 'pt', 'de', 'ar']:
            lang = 'en'

        return [self.template_name_base.format(lang)]

    def get_context_data(self, **kwargs):
        context = super().get_context_data(**kwargs)
        price_range_obj = self.object # This is the PriceRange object (e.g., 'lite')

        # Base queryset: Ads linked to the current PriceRange object
        # The related_name defined in your Ad model is 'ads'
        product_list_queryset = price_range_obj.ads.all()

        # Order the list of products/ads
        product_list = product_list_queryset.order_by('-created_at')

        # Attach the final list to the context, prefetching media for performance
        context['product_list'] = product_list.prefetch_related('images', 'videos')

        # Add all price ranges to the context for navigation/sidebar
        context['price_range_list'] = PriceRange.objects.all()

        return context

class ApplicationConditionDetailView(DetailView):
    """
    A DetailView to show a list of content (Ads/Products) associated
    with a specific Application Condition.
    """
    # Use the ApplicationCondition model
    model = ApplicationCondition

    # Use a dynamic template name, following your existing pattern
    template_name_base = "ads/application_condition_detail_{}.html"

    # Define the context variable name for the ApplicationCondition object
    context_object_name = 'application_condition'

    # The slug field name in the URL
    slug_url_kwarg = 'slug'

    def get_template_names(self):
        """Overrides the template name based on the active language."""
        # Ensure translation is imported (or imported at the top of the file)
        lang = translation.get_language()

        # Build the template name, falling back to 'en'
        # Adjust the list of supported languages as needed
        if lang not in ['en', 'uk', 'es', 'pt', 'de', 'ar']:
            lang = 'en'

        return [self.template_name_base.format(lang)]

    def get_context_data(self, **kwargs):
        context = super().get_context_data(**kwargs)
        condition_obj = self.object # This is the ApplicationCondition object

        # Base queryset: Ads linked to the current ApplicationCondition object
        # Uses the related_name defined in the content model: 'conditioned_ads'
        product_list_queryset = condition_obj.conditioned_ads.filter(is_available=True)

        # --- Logic to apply specific ordering/filters based on the Condition type ---
        condition_slug = condition_obj.slug
        product_list = product_list_queryset.all() # Start with the filtered set

        if condition_slug == 'high-performance':
            # Prioritize by a performance-related field (e.g., internal benchmark score)
            # Assuming an 'performance_score' field exists on your Ad/Product model
            product_list = product_list.order_by('-relevance_score', '-created_at')

        elif condition_slug == 'high-portability':
            # Maybe order by the number of supported platforms (assuming a count field)
            # Assuming 'platform_count' field exists
            product_list = product_list.order_by('-popularity', '-created_at')

        elif condition_slug == 'predictable-deliverables':
            # Order by project maturity or reliability score
            # Assuming 'reliability_score' field exists
            product_list = product_list.order_by('-rating', '-created_at')

        elif condition_slug == 'gdpr-compliance':
            # For compliance, maybe just newest first, as the filtering is the main requirement
            product_list = product_list.order_by('-created_at')

        else:
            # Default ordering for other slugs
            product_list = product_list.order_by('-created_at')

        # Attach the final list to the context, prefetching media for performance
        # Assumes your Ad/Product model has 'images' and 'videos' related managers
        context['product_list'] = product_list.prefetch_related('images', 'videos')

        # Add all active application conditions to the context for navigation
        context['condition_list'] = ApplicationCondition.objects.filter(is_active=True).order_by('order_level', 'condition_name')

        return context

class TextPreferenceDetailView(DetailView):
    """
    Displays a list of products/ads filtered by a specific text localization preference.
    """
    model = TextPreference

    # Define the template name pattern
    template_name_base = "ads/text_preference_detail_{}.html"

    # Define the context variable name for the preference object
    context_object_name = 'text_preference_status'

    # The slug field name in the URL
    slug_url_kwarg = 'slug'

    def get_template_names(self):
        """Overrides the template name based on the active language."""
        lang = translation.get_language()

        # Build the template name, falling back to 'en'
        if lang not in ['en', 'uk', 'es', 'pt', 'de', 'ar']:
            lang = 'en'

        return [self.template_name_base.format(lang)]

    def get_context_data(self, **kwargs):
        context = super().get_context_data(**kwargs)
        preference_obj = self.object # This is the TextPreference object

        product_list_queryset = preference_obj.products_with_preference.all()

        # Filter for availability (assuming 'is_available=True' is the correct field)
        try:
             product_list_queryset = product_list_queryset.filter(is_available=True)
        except FieldError:
             pass

        # Order by newest first
        product_list = product_list_queryset.order_by('-created_at')

        context['product_list'] = product_list.prefetch_related('images', 'videos')
        context['preference_list'] = TextPreference.objects.all().order_by('preference_name')

        return context

class FunctionalityDetailView(DetailView):
    """
    A DetailView to show a list of content (Products/Ads) associated
    with a specific Functionality.
    """
    # Use the Functionality model
    model = Functionality

    # Use a dynamic template name, following your existing pattern
    template_name_base = "ads/functionality_detail_{}.html"

    # Define the context variable name for the Functionality object
    context_object_name = 'functionality'

    # The slug field name in the URL must match the url pattern
    slug_url_kwarg = 'slug'

    def get_template_names(self):
        """Overrides the template name based on the active language."""
        # Get the active language
        lang = translation.get_language()

        # Build the template name, falling back to 'en'
        # Adjust the list of supported languages as needed
        if lang not in ['en', 'uk', 'es', 'pt', 'de', 'ar']:
            lang = 'en'

        return [self.template_name_base.format(lang)]

    def get_context_data(self, **kwargs):
        context = super().get_context_data(**kwargs)
        functionality_obj = self.object # This is the Functionality object

        # Base queryset: Products linked to the current Functionality object
        # IMPORTANT: This assumes your Product/Ad model has a ManyToMany field
        # that uses the related_name: 'functional_products'
        try:
            product_list_queryset = functionality_obj.products_by_functionality.filter(is_available=True)
        except AttributeError:
            # Handle the case where the related_name might be different or the link doesn't exist
            # You'll need to adjust 'functional_products' to your actual related_name
            product_list_queryset = Product.objects.none() # Or log an error

        product_list = product_list_queryset.all() # Start with the filtered set

        # --- Logic to apply specific ordering/filters based on the Functionality slug ---
        functionality_slug = functionality_obj.slug

        # Example custom ordering based on functionality
        if functionality_slug == 'e-commerce':
            # E-commerce products might be ordered by conversion rate or sales volume
            product_list = product_list.order_by( '-rating', '-created_at')

        elif functionality_slug == 'fintech':
            # Fintech products might be ordered by security rating or user trust score
            product_list = product_list.order_by('-security_standard', '-created_at')

        elif functionality_slug == 'work-efficiency':
            # Work-efficiency products might be ordered by integration count or reviews
            product_list = product_list.order_by('-integration_list', '-created_at')

        elif functionality_slug == 'wellness':
            # Wellness products might be ordered by user rating or clinical studies
            product_list = product_list.order_by('-rating', '-created_at')

        else:
            # Default ordering for other slugs (education, utilitarian, virtual, etc.)
            product_list = product_list.order_by('-popularity', '-created_at')

        # Attach the final list to the context
        # Prefetch related media (images/videos) for performance (adjust fields as needed)
        context['product_list'] = product_list.prefetch_related('images', 'videos')

        # Add all active functionalities to the context for navigation/sidebar
        context['functionality_list'] = Functionality.objects.filter(is_active=True).order_by('functionality_name')

        return context

class TargetAudienceDetailView(DetailView):
    """
    A DetailView to show a list of content (Products/Ads) associated
    with a specific Target Audience.
    """
    # Use the TargetAudience model
    model = TargetAudience

    # Use a dynamic template name, following your existing pattern
    template_name_base = "ads/target_audience_detail_{}.html"

    # Define the context variable name for the TargetAudience object
    context_object_name = 'target_audience'

    # The slug field name in the URL must match the url pattern
    slug_url_kwarg = 'slug'

    def get_template_names(self):
        """Overrides the template name based on the active language."""
        # Get the active language
        lang = translation.get_language()

        # Build the template name, falling back to 'en'
        # Adjust the list of supported languages as needed
        if lang not in ['en', 'uk', 'es', 'pt', 'de', 'ar']:
            lang = 'en'

        return [self.template_name_base.format(lang)]

    def get_context_data(self, **kwargs):
        context = super().get_context_data(**kwargs)
        audience_obj = self.object  # This is the TargetAudience object

        # Base queryset: Products linked to the current Target Audience object
        # IMPORTANT: This assumes your Product/Ad model has a ManyToMany field
        # that uses the related_name: 'audience_products' to link back to TargetAudience.
        try:
            # **ADJUST 'products_by_audience' to your actual related_name**
            product_list_queryset = audience_obj.products_by_audience.filter(is_available=True)
        except AttributeError:
            # Handle the case where the related_name might be different or the link doesn't exist
            product_list_queryset = Product.objects.none() # Make sure to import Product

        product_list = product_list_queryset.all()  # Start with the filtered set

        # --- Logic to apply specific ordering/filters based on the Target Audience slug ---
        audience_slug = audience_obj.slug

        # Example custom ordering based on audience
        if audience_slug == 'small-business-owners':
            # This audience might prefer products ordered by ROI or budget
            product_list = product_list.order_by('-roi_potential', 'price')

        elif audience_slug == 'students':
            # Students might prefer free or cheap products, ordered by popularity
            product_list = product_list.order_by('price', '-popularity')

        elif audience_slug == 'seniors':
            # Seniors might prefer products ordered by ease of use or trust score
            product_list = product_list.order_by('-ease_of_use_score', '-created_at')

        elif audience_slug == 'remote-workers':
            # Remote workers might prefer products ordered by integration with remote tools
            product_list = product_list.order_by('-integration_count', '-user_rating')

        else:
            # Default ordering for other slugs (gamers, parents, etc.)
            product_list = product_list.order_by('-rating', '-created_at')

        # Attach the final list to the context
        # Prefetch related media (images/videos) for performance (adjust fields as needed)
        context['product_list'] = product_list.prefetch_related('images', 'videos')

        # Add all active audiences to the context for navigation/sidebar
        context['audience_list'] = TargetAudience.objects.filter(is_active=True).order_by('audience_name')

        return context

class OperatingSystemDetailView(DetailView):
    """
    A DetailView to show the details of a specific OperatingSystem,
    including a list of all compatible Computer Components.
    """
    model = OperatingSystem
    context_object_name = 'os_obj'

    slug_url_kwarg = 'slug'
    slug_field = 'slug'

    # --- Template Name Logic ---
    template_name_base = "ads/os_detail_{}.html"

    def get_template_names(self):
        """Overrides the template name based on the active language."""
        lang = translation.get_language()
        if lang not in ['en', 'uk', 'es', 'pt', 'de', 'ar']:
            lang = 'en'
        return [self.template_name_base.format(lang)]
    # ---------------------------

    def get_context_data(self, **kwargs):
        """
        Retrieves the base context and adds the list of compatible components
        using the correct reverse relationship and field names.
        """
        context = super().get_context_data(**kwargs)
        os_instance = self.object

        # 3. Fetch the components using the correct reverse manager ('products_by_os')
        #    and the correct field names for filtering ('is_available') and ordering ('title').
        try:
            # FIX 1: Use 'is_available' for filtering
            # FIX 2: Use 'title' for ordering
            component_list = os_instance.products_by_os.filter(is_available=True).order_by('title')

        except FieldError as e:
            # This handles errors if 'is_available' or 'title' are still wrong.
            print(f"Database Field Error in View: {e}")
            # Fallback to display all components without filtering/ordering
            component_list = os_instance.products_by_os.all()

        except AttributeError:
            component_list = [] # Fallback for wrong manager name

        # 4. Add the component list to the context
        context['component_list'] = component_list

        return context

class ComputerComponentDetailView(DetailView):
    """
    A DetailView to show the details of a specific ComputerComponent.

    The 'model_number' field is unique and is used as the lookup slug
    since it aligns well with a unique identifier.
    """
    model = ComputerComponent
    context_object_name = 'component_obj'

    # Use the unique 'model_number' field on the model for slug lookup
    #slug_field = 'slug'
    # Map the URL parameter 'slug' to the model field 'model_number'
    slug_url_kwarg = 'slug'
    slug_field = 'slug'
    # --- Template Name Logic (Optional, based on your HighlightStage example) ---
    template_name_base = "ads/component_detail_{}.html"

    def get_template_names(self):
        """Overrides the template name based on the active language."""
        lang = translation.get_language()
        if lang not in ['en', 'uk', 'es', 'pt', 'de', 'ar']:
            lang = 'en'
        return [self.template_name_base.format(lang)]
    # ----------------------------------------------------------------------------

class DeviceCompatibilityDetailView(DetailView):
    """
    A DetailView to show products/applications compatible with a specific device type.
    """
    model = DeviceCompatibility
    template_name_base = "ads/compatible_detail_{}.html"
    context_object_name = 'device_compatibility_type'
    slug_url_kwarg = 'slug'

    def get_template_names(self):
        """Overrides the template name based on the active language."""
        lang = translation.get_language()
        if lang not in ['en', 'uk', 'es', 'pt', 'de', 'ar']:
            lang = 'en'
        return [self.template_name_base.format(lang)]

    def get_context_data(self, **kwargs):
        context = super().get_context_data(**kwargs)
        device_obj = self.object # This is the DeviceCompatibility object

        # Use the related_name: 'compatible_products'
        product_list_queryset = device_obj.compatible_products.all()

        # Assuming filter for available products and ordering
        # NOTE: You might need to adjust the filtering based on your Ad/Product model
        product_list = product_list_queryset.order_by('-created_at')
        # Example of better filtering:
        # product_list = product_list_queryset.filter(is_available=True).order_by('-created_at')

        # Attach the final list to the context
        context['product_list'] = product_list.prefetch_related('images', 'videos')

        # Add all compatibility types to the context for navigation
        context['compatibility_list'] = DeviceCompatibility.objects.all()

        return context

class ApplicationPerformanceManagementDetailView(DetailView):
    # Use the ApplicationPerformanceManagement model
    model = ApplicationPerformanceManagement

    # Use a dynamic template name, following your existing pattern
    template_name_base = "ads/apm_classification_detail_{}.html"

    # Define the context variable name for the classification object
    # This matches your desired context name: 'apm_classification'
    context_object_name = 'apm_classification'

    # The slug field name in the URL
    slug_url_kwarg = 'slug'

    def get_template_names(self):
        """Overrides the template name based on the active language."""
        # Ensure translation is imported at the top of the file
        lang = translation.get_language()

        # Check for supported languages (as per your existing logic)
        supported_langs = ['en', 'uk', 'es', 'pt', 'de', 'ar']
        if lang not in supported_langs:
            lang = 'en' # Default fallback

        # Return the dynamically formatted template name
        return [self.template_name_base.format(lang)]

    def get_context_data(self, **kwargs):
        # Always call the superclass method first to get the base context
        context = super().get_context_data(**kwargs)

        # self.object is the ApplicationPerformanceManagement object fetched by DetailView
        classification_obj = self.object

        # --- Base queryset: Metrics/Transactions linked to the current APM Classification ---

        # This replaces the entire simulated data block.
        # ASSUMPTION: The related name on the metric/transaction model pointing back to APM is 'transactions'.
        transaction_list_queryset = classification_obj.transactions.all()

        # Order the list of metrics/transactions
        transaction_list = transaction_list_queryset.order_by('-updated_at')

        # Attach the final list to the context
        # (You might want to prefetch related fields here if your transaction model has them)
        context['transaction_list'] = transaction_list

        # Add all APM classifications to the context for navigation
        # Use .order_by() for predictable results
        context['apm_classification_list'] = self.model.objects.all().order_by('slug')

        return context

class RobotsTxtView(TemplateView):
    """
    Serves the robots.txt file with the correct content type.
    The actual content is loaded from the 'robots.txt' template file.
    """
    template_name = "ads/robots.txt"
    content_type = "text/plain"

class SpecialFeatureDetailView(DetailView):
    """
    View to display a single SpecialFeature and a list of related ads/items.
    """
    # Use the SpecialFeature model
    model = SpecialFeature

    # Use a dynamic template name, following your existing pattern
    template_name_base = "ads/special_feature_detail_{}.html"
    # Example template names: 'ads/special_feature_detail_en.html', 'ads/special_feature_detail_uk.html'

    # Define the context variable name for the special feature object
    context_object_name = 'special_feature'

    # The slug field name in the URL (matches the model)
    slug_url_kwarg = 'slug'

    paginate_by = 3

    def get_template_names(self):
        """Overrides the template name based on the active language."""
        # Ensure translation is imported at the top of the file
        lang = translation.get_language()

        # Build the template name, falling back to 'en'
        # Adjust the list of languages as needed
        if lang not in ['en', 'uk', 'es', 'pt', 'de', 'ar']:
            lang = 'en'

        return [self.template_name_base.format(lang)]

    def get_context_data(self, **kwargs):

        context = super().get_context_data(**kwargs)
        feature_obj = self.object # This is the SpecialFeature object (e.g., 'Air Conditioning')

        try:
            # Base queryset: Ads/Items linked to the current SpecialFeature object
            product_list_queryset = feature_obj.ads.all()
        except AttributeError:

            product_list_queryset = [] # Fallback or just let the exception propagate if you want to enforce 'ads'

        # Order the list by newest first (common for listing ads/items)
        product_list = product_list_queryset.order_by('-created_at')

        paginator = Paginator(product_list, self.paginate_by)
        page_number = self.request.GET.get('page')

        try:
            page_obj = paginator.get_page(page_number)
        except PageNotAnInteger:
            page_obj = paginator.page(1)
        except EmptyPage:
            page_obj = paginator.page(paginator.num_pages)

        context['page_obj'] = page_obj
        #context['product_list'] = product_list.prefetch_related('images', 'videos')      #to pagination

        context['product_list'] = page_obj.object_list.prefetch_related('images', 'videos')

        # Add ALL special features to the context for navigation/sidebar, ordered by name
        context['special_feature_list'] = SpecialFeature.objects.all().order_by()

        return context


class RuntimeStabilityDetailView(DetailView):
    """
    View to display a single RuntimeStability metric and a list of related ads/items.
    """
    model = RuntimeStability
    template_name_base = "ads/stability_detail_{}.html" # Adjusted template name
    context_object_name = 'stability_metric' # Adjusted context object name
    slug_url_kwarg = 'slug'
    paginate_by = 7 # Kept pagination size

    def get_template_names(self):
        """Overrides the template name based on the active language."""
        lang = translation.get_language()
        # Adjust the list of languages as needed
        if lang not in ['en', 'uk', 'es', 'pt', 'de', 'ar']:
            lang = 'en'
        return [self.template_name_base.format(lang)]

    def get_context_data(self, **kwargs):
        context = super().get_context_data(**kwargs)
        metric_obj = self.object # This is the RuntimeStability object

        # Base queryset: Ads/Items linked to the current RuntimeStability object
        # Uses the 'ads' related_name defined in the M2M field
        try:
            product_list_queryset = metric_obj.ads.all()
        except AttributeError:
            product_list_queryset = []

        # Order the list by newest first
        # Assuming the Ad model has a 'created_at' field
        product_list = product_list_queryset.order_by('-created_at')

        # Pagination logic
        paginator = Paginator(product_list, self.paginate_by)
        page_number = self.request.GET.get('page')
        try:
            page_obj = paginator.get_page(page_number)
        except PageNotAnInteger:
            page_obj = paginator.page(1)
        except EmptyPage:
            page_obj = paginator.page(paginator.num_pages)

        context['page_obj'] = page_obj
        # Assuming Ads have 'images' and 'videos' relationships
        context['product_list'] = page_obj.object_list.prefetch_related('images', 'videos')

        # Add ALL stability metrics to the context for navigation/sidebar
        context['stability_list'] = RuntimeStability.objects.all().order_by('stability_name')

        return context

class NavigationalQualityDetailView(DetailView):
    """
    View to display a single NavigationalQuality metric and a list of related ads/items.
    """
    model = NavigationalQuality # Use the new model

    # Dynamic template name
    template_name_base = "ads/navigational_quality_detail_{}.html"

    # Define the context variable name
    context_object_name = 'quality_metric' # Changed context variable

    # The slug field name in the URL
    slug_url_kwarg = 'slug'

    paginate_by = 3

    def get_template_names(self):
        """Overrides the template name based on the active language."""
        # Assume translation is imported correctly
        lang = translation.get_language()
        if lang not in ['en', 'uk', 'es', 'pt', 'de', 'ar']:
            lang = 'en'
        return [self.template_name_base.format(lang)]

    def get_context_data(self, **kwargs):
        context = super().get_context_data(**kwargs)
        metric_obj = self.object # This is the NavigationalQuality object

        # Initialize as an empty QuerySet for safety, which supports .order_by()
        # This line is correct
        # product_list_queryset = self.model.objects.none()

        product_list_queryset = metric_obj.ads.all()

        # START: All code below must be indented to be inside the function

        try:
            # Base queryset: Ads/Items linked to the current metric object
            # Ensure 'quality_ads' is the correct related_name on the Ad model
            product_list_queryset = metric_obj.ads.all()

            # Apply ordering here, where it is definitely a QuerySet
            # product_list is not strictly needed here if we paginate product_list_queryset
            product_list_queryset = product_list_queryset.order_by('-created_at')

        except AttributeError:
            # If 'quality_ads' is wrong, this sets the QuerySet to empty
            product_list_queryset = self.model.objects.none() # Or simply set it to []

        # --- PAGINATION ---
        # The Paginator needs the full QuerySet/List to determine total pages.
        paginator = Paginator(product_list_queryset, self.paginate_by)
        page_number = self.request.GET.get('page')

        try:
            page_obj = paginator.get_page(page_number)
        except PageNotAnInteger:
            page_obj = paginator.page(1)
        except EmptyPage:
            page_obj = paginator.page(paginator.num_pages)

        # --- CONTEXT ---
        context['page_obj'] = page_obj
        # We perform prefetch_related here to run one smart query instead of many.
        context['product_list'] = page_obj.object_list.prefetch_related('images', 'videos')

        # Add ALL quality metrics to the context for navigation/sidebar
        # Ensure NavigationalQuality is correctly imported in views.py
        context['navigational_quality_list'] = NavigationalQuality.objects.all().order_by('quality_name')

        # FINAL LINE: The return statement must also be indented correctly.
        return context

class NetworkMetricDetailView(DetailView):
    """
    View to display a single NetworkMetric and a list of related ads/items.
    """
    model = NetworkMetric
    # Renamed template base to reflect the new model
    template_name_base = "ads/network_metric_detail_{}.html"
    context_object_name = 'network_metric'
    slug_url_kwarg = 'slug'
    paginate_by = 10 # Slightly increased pagination size

    def get_template_names(self):
        """Overrides the template name based on the active language."""
        lang = translation.get_language()
        if lang not in ['en', 'uk', 'es', 'pt', 'de', 'ar']:
            lang = 'en'
        return [self.template_name_base.format(lang)]

    def get_context_data(self, **kwargs):
        context = super().get_context_data(**kwargs)
        metric_obj = self.object # This is the NetworkMetric object

        # Base queryset: Ads/Items linked to the current NetworkMetric object
        # Uses the 'ads' related_name defined in the Ad model's M2M field
        product_list_queryset = metric_obj.ads.filter(is_available=True) # Added filter for active ads

        # Order the list by newest first (assuming 'created_at' exists)
        product_list = product_list_queryset.order_by('-created_at')

        # Pagination logic
        paginator = Paginator(product_list, self.paginate_by)
        page_number = self.request.GET.get('page')

        try:
            page_obj = paginator.get_page(page_number)
        except PageNotAnInteger:
            page_obj = paginator.page(1)
        except EmptyPage:
            page_obj = paginator.page(paginator.num_pages)

        context['page_obj'] = page_obj
        # Pre-fetch relations for performance (assuming 'images' and 'videos' exist on Ad)
        context['product_list'] = page_obj.object_list.prefetch_related('images', 'videos')

        # Add ALL network metrics to the context for navigation/sidebar (Enhanced feature)
        context['all_network_metrics'] = NetworkMetric.objects.all().order_by('metric_name')

        return context

class ScalabilityOptionDetailView(DetailView):
    """
    View to display a single ScalabilityOption (e.g., 'Concurrent Users')
    and a paginated list of related ads/items that support this option.
    """
    model = ScalabilityOption
    # Use a descriptive template name
    template_name_base = "ads/scalability_option_detail_{}.html"
    context_object_name = 'scalability_option'
    slug_url_kwarg = 'slug'
    paginate_by = 10

    def get_template_names(self):
        """Overrides the template name based on the active language."""
        lang = translation.get_language()
        # Fallback to a default language
        if lang not in ['en', 'uk', 'es', 'pt', 'de', 'ar']:
            lang = 'en'
        return [self.template_name_base.format(lang)]

    def get_context_data(self, **kwargs):
        context = super().get_context_data(**kwargs)
        option_obj = self.object # This is the ScalabilityOption object

        # Base queryset: Ads/Items linked to the current ScalabilityOption object
        # Assumes 'ads' is the related_name from the Ad model's M2M field
        product_list_queryset = option_obj.ads.filter(is_available=True)

        # Order by newest first (assuming 'created_at' exists on Ad model)
        product_list = product_list_queryset.order_by('-created_at')

        # Pagination logic
        paginator = Paginator(product_list, self.paginate_by)
        page_number = self.request.GET.get('page')

        try:
            page_obj = paginator.get_page(page_number)
        except PageNotAnInteger:
            page_obj = paginator.page(1)
        except EmptyPage:
            page_obj = paginator.page(paginator.num_pages)

        context['page_obj'] = page_obj
        # Pre-fetch related data for performance
        context['product_list'] = page_obj.object_list.prefetch_related('images', 'videos')

        # Add ALL scalability options to the context for navigation/sidebar
        context['all_scalability_options'] = ScalabilityOption.objects.all().order_by('option_name')

        return context


#404
from django.http import JsonResponse
from django.views.defaults import page_not_found

def custom_404(request, exception):
    if request.headers.get('x-requested-with') == 'XMLHttpRequest' or request.content_type == 'application/json':
        return JsonResponse({
            'error': 'Resource not found',
            'status_code': 404
        }, status=404)
    else:
        return page_not_found(request, exception)

# 502
import json
from django.http import JsonResponse, HttpResponseServerError
from django.views.decorators.http import require_GET

@require_GET # Ensures this view only responds to GET requests
def get_some_data(request):
    try:
        # 1. Model: Fetch data from the database
        data = {
            'items': ['Data Item 1', 'Data Item 2', 'Data Item 3'],
            'status': 'success'
        }

        # 2. Return success (Status 200)
        return JsonResponse(data)

    except Exception as e:
        # If an error happens *inside* the application (e.g., database query fails),
        # Django usually returns a 500 Internal Server Error, *not* a 502.
        print(f"Internal error: {e}")
        return HttpResponseServerError(json.dumps({'error': 'Internal server error'}), content_type='application/json', status=500)



from django.views.generic import ListView
'''
class ServiceSelectionView(ListView):
    """
    Display all available services for selection
    """
    model = Service
    template_name = 'ads/service_selection.html'
    context_object_name = 'services'
'''
from django.views import View
from django.shortcuts import redirect
from django.contrib import messages
#from .models import Service

from django.views import View
from django.shortcuts import redirect
from django.contrib import messages
from django.core.exceptions import ObjectDoesNotExist
import logging

logger = logging.getLogger(__name__)

class AppointmentRedirectView(View):
    """
    Handles the redirect to start the appointment booking process
    """

    def get(self, request, *args, **kwargs):
        """
        Handle GET requests - start new appointment process
        """
        try:
            # Import inside try block to catch import errors
            from appointment.models import Service

            # Get the first available service
            service = Service.objects.first()

            if not service:
                messages.error(
                    request,
                    "No appointment services are currently available. Please contact us for assistance."
                )
                logger.warning("No services found for appointment booking")
                return redirect('ads:cart_detail')

            # Log successful redirect
            logger.info(f"Redirecting to appointment for service: {service.name} (ID: {service.id})")

            # Success - redirect to appointment booking for this service
            #return redirect('appointment:appointment_request', service_id=service.id)
            ####return render(request, 'ads/appointment/appointments.html', {'service_id': service_id})

            #return redirect('appointment:appointment_request', service_id=service.id)

                    # 🛑 The original line below was incorrect: it tried to render a template
                    # while passing an undeclared variable 'service_id' and overriding the redirect logic.
                    # return render(request, 'ads/appointment/appointments.html', {'service_id': service_id})

        #except ImportError:
         #   messages.error(
         #       request,
         #       "Appointment management system dependencies are missing or misconfigured."
         #   )
         #   logger.error("Appointment service Service model could not be imported.")
         #   return redirect('ads:cart_detail')
        #except Exception as e:
         #   logger.error(f"An unexpected error occurred during appointment redirect: {e}")
         #   messages.error(request, "An unexpected error occurred.")
         #   return redirect('ads:cart_detail')

#def appointment_request(request, service_id):
    # Your logic here
 #   return render(request, 'ads/appointment/appointments.html', {'service_id': service_id})

        except ObjectDoesNotExist:
            logger.error("Service model or no services found")
            messages.error(
                request,
                "Service configuration error. Please contact support."
            )
            return redirect('ads:cart_detail')
        except ImportError as e:
            logger.error(f"Import error in AppointmentRedirectView: {e}")
            messages.error(
                request,
                "System configuration error. Please contact support."
            )
            return redirect('ads:cart_detail')
        except Exception as e:
            # Log the error for debugging
            logger.error(f"Unexpected error in AppointmentRedirectView: {str(e)}", exc_info=True)

            messages.error(
                request,
                "We're experiencing technical difficulties. Please try again or contact support."
            )
            return redirect('ads:cart_detail')

    def post(self, request, *args, **kwargs):
        """
        Handle POST requests - same as GET for this view
        """
        return self.get(request, *args, **kwargs)

        from django.http import HttpResponseRedirect

from django.urls import reverse

class SimpleAppointmentRedirectView(View):
    """
    Ultra-simple redirect view to isolate the issue
    """
    def get(self, request, *args, **kwargs):
        try:
            # Try direct URL construction instead of reverse
            service_id = 1  # Hardcode a service ID temporarily
            redirect_url = f'/appointment/request/{service_id}/'
            return HttpResponseRedirect(redirect_url)
        except Exception as e:
            # Fallback to home page
            return HttpResponseRedirect('/')

    def post(self, request, *args, **kwargs):
        return self.get(request, *args, **kwargs)

'''
# In ads/views.py
from django.http import JsonResponse

def debug_system_status(request):
    status = {
        'django_debug': settings.DEBUG,
        'appointment_installed': 'appointment' in settings.INSTALLED_APPS,
        'services_count': 0,
        'urls_working': False,
    }

    try:
        from appointment.models import Service
        status['services_count'] = Service.objects.count()

        # Test URL reversal
        from django.urls import reverse
        reverse('appointment:appointment_request', kwargs={'service_id': 1})
        status['urls_working'] = True

    except Exception as e:
        status['error'] = str(e)

    return JsonResponse(status)
'''

class RedirectView(TemplateView):
        def get(self, request, *args, **kwargs):
            # Check if a language change has been requested in the URL
            lang_code = request.GET.get('lang_code')
            if lang_code:
                translation.activate(lang_code)
                request.session[translation.LANGUAGE_SESSION_KEY] = lang_code
                response = redirect(request.GET.get('next', '/'))  # Redirect after language change
                return response

            # Get the current language from the request
            lang = translation.get_language()

            if lang == 'en':
                self.template_name = 'appointment/appointments_en.html'
            if lang == 'uk':
                self.template_name = 'appointment/appointments_uk.html'
            elif lang == 'es':
                self.template_name = 'appointment/appointments_es.html'
            elif lang == 'pt':
                self.template_name = 'appointment/appointments_pt.html'
            elif lang == 'de':
                self.template_name = 'appointment/appointments_de.html'
            elif lang == 'ar':
                self.template_name = 'appointment/appointments_ar.html'
            else:
                self.template_name = 'appointment/common_terms_en.html'

            return super().get(request, *args, **kwargs)

from django.shortcuts import redirect, render
from django.urls import reverse
from django.contrib import messages
from .models import AppointmentRequest, AppointmentConfig  # Import your model

def appointment_request_submit(request):
    if request.method == 'POST':
        # Extract form data
        full_name = request.POST.get('full_name')
        email = request.POST.get('email')
        phone_number = request.POST.get('phone_number')
        preferred_date = request.POST.get('date')
        preferred_time = request.POST.get('start_time')
        requested_service = request.POST.get('service')
        staff_member_id = request.POST.get('staff_member')

        # Validate required fields
        if not all([full_name, email, preferred_date, preferred_time, requested_service]):
            messages.error(request, "Please fill in all required fields.")
            return redirect('appointment:appointment_request', service_id=1)

        # Save the appointment request
        appointment = AppointmentRequest(
            full_name=full_name,
            email=email,
            phone_number=phone_number,
            preferred_date=preferred_date,
            preferred_time=preferred_time,
            requested_service=requested_service,
            # Add other fields as needed
        )
        appointment.save()

        # Optionally, add a success message
        messages.success(request, "Your appointment has been scheduled!")

        # Redirect to checkout
        return redirect('ads:checkout_form')

    # If not POST, redirect back to the appointment form
    return redirect('appointment:appointment_request', service_id=1)

# ads/views.py
from django.shortcuts import render

def checkout_form(request):
    # Your checkout logic here
    return render(request, 'ads/checkout.html')




# quilt-pattern
# ads/views.py
import math
from django.http import HttpResponse
import xml.etree.ElementTree as ET

# Dimensions configured to a precise grid mapping
PATCH_SIZE = 100
CANVAS_WIDTH = PATCH_SIZE * 4
CANVAS_HEIGHT = PATCH_SIZE * 2

# Professional corporate design color tokens
COLOR_NAVY = "#1e293b"
COLOR_SLATE = "#94a3b8"
COLOR_LIGHT = "#f1f5f9"  # Off-white

def c_patch(root, start_x, start_y):
    SCALE = 0.5
    radius = (PATCH_SIZE // 2) * SCALE
    cx = start_x + radius
    cy = start_y + radius

    def get_octagon_points(cx, cy, r):
        points = []
        for i in range(8):
            angle = math.radians(i * 45)
            x = cx + r * math.cos(angle)
            y = cy + r * math.sin(angle)
            points.append(f"{x:.1f},{y:.1f}")
        return " ".join(points)

    outer_points = get_octagon_points(cx, cy, radius)
    ET.SubElement(root, "polygon", {
        "points": outer_points,
        "fill": COLOR_NAVY
    })

    inner_points = get_octagon_points(cx, cy, radius - 10)
    ET.SubElement(root, "polygon", {
        "points": inner_points,
        "fill": COLOR_LIGHT
    })


def d_patch(root, start_x, start_y):

    radius = PATCH_SIZE // 2
    cx = start_x + radius
    cy = start_y + radius

    def get_hexagon_points(cx, cy, r):
        points = []
        for i in range(6):
            # 60 degrees per vertex (in radians)
            angle = math.radians(i * 60)
            x = cx + r * math.cos(angle)
            y = cy + r * math.sin(angle)
            points.append(f"{x:.1f},{y:.1f}")
        return " ".join(points)

    outer_points = get_hexagon_points(cx, cy, radius)
    ET.SubElement(root, "polygon", {
        "points": outer_points,
        "fill": COLOR_SLATE
    })

    inner_points = get_hexagon_points(cx, cy, radius - 20)
    ET.SubElement(root, "polygon", {
        "points": inner_points,
        "fill": COLOR_NAVY
    })

def _dynamic__quilt_svg(request):
    """
    Django view processing loop constructs and serves the canvas matrix
    directly as an image stream without local disk reads.
    """
    # Initialize root node with explicit background transparency style rules
    root = ET.Element("svg", {
        "xmlns": "http://www.w3.org/2000/svg",
        "width": str(CANVAS_WIDTH),
        "height": str(CANVAS_HEIGHT),
        "viewBox": f"0 0 {CANVAS_WIDTH} {CANVAS_HEIGHT}",
        "style": "background-color: transparent;"
    })

    # Add an explicit master grouping wrapper set to 70% opacity (0.7)
    group = ET.SubElement(root, "g", {
        "opacity": "0.7"
    })

    # Render Row 1 Grid Matrix Array Configuration (y = 0)
    d_patch(group, 0, 0)
    c_patch(group, PATCH_SIZE, 0)
    d_patch(group, PATCH_SIZE * 2, 0)
    c_patch(group, PATCH_SIZE * 3, 0)

    # Render Row 2 Alternating Pattern Offset Matrix Configuration (y = PATCH_SIZE)
    c_patch(group, 0, PATCH_SIZE)
    d_patch(group, PATCH_SIZE, PATCH_SIZE)
    c_patch(group, PATCH_SIZE * 2, PATCH_SIZE)
    d_patch(group, PATCH_SIZE * 3, PATCH_SIZE)

    # Compile vector graph nodes to standard encoded XML byte lines
    svg_bytes = ET.tostring(root, encoding="utf-8", method="xml")

    # Build dynamic streaming payload container
    response = HttpResponse(svg_bytes, content_type="image/svg+xml")
    response["Cache-Control"] = "public, max-age=86400"

    return response



import random
from django.shortcuts import render
from django.http import JsonResponse

def index_guess_game(request):
    names = ['Test_item1', 'Mehran', 'Simba', 'Django', 'Test_item2']

    if request.method == "POST":
        # CRITICAL: If 'target_index' is missing, default to 0 to prevent crash
        current_idx = request.session.get('target_index')

        # If the session expired or is blank, we reset it here
        if current_idx is None:
            current_idx = 0

        user_input = request.POST.get('answer', '').strip()

        try:
            correct_answer = names[current_idx]
            if user_input.lower() == correct_answer.lower():
                result = "Good job!"
            else:
                result = f"Correct answer was {correct_answer}."
        except (IndexError, TypeError):
            result = "Index error. Resetting..."

        # Pick next index
        next_idx = random.randint(0, len(names) - 1)
        request.session['target_index'] = next_idx

        # Force Django to save the session immediately
        request.session.modified = True

        return JsonResponse({
            'feedback': result,
            'new_index': next_idx
        })

    # --- Initial Page Load ---
    idx = random.randint(0, len(names) - 1)
    request.session['target_index'] = idx


from django.shortcuts import render

def ios_3d_view(request):
    # Pass the strict phrase as context to your template
    context = {
        'text_to_render': 'IOS INTERFACE APPLICATION'
    }
    return render(request, 'ios_text_3d.html', context)



from django.contrib.syndication.views import Feed
from django.shortcuts import get_object_or_404
from django.utils.feedgenerator import Rss201rev2Feed
from ads.models import Article

class RichExtendedRssFeed(Rss201rev2Feed):
    """
    Extends native RSS template logic to render item blocks
    and map custom content namespaces cleanly.
    """
    def root_attributes(self):
        attrs = super().root_attributes()
        attrs['xmlns:content'] = 'http://purl.org/rss/1.0/modules/content/'
        attrs['xmlns:dc'] = 'http://purl.org/dc/elements/1.1/'
        return attrs

    def add_item_elements(self, handler, item):
        # CRITICAL ENGINE HOOK: Executes generation of native item tags
        # (title, link, description, pubDate, guid)
        super().add_item_elements(handler, item)

        # Author signature node mapping
        handler.addQuickElement('dc:creator', 'IT Engineering Repository Engine')

        # Injects full-text layout body if compiled by views
        if item.get('content_encoded'):
            handler.startElement('content:encoded', {})
            handler.ignorableWhitespace(f"<![CDATA[{item['content_encoded']}]]>")
            handler.endElement('content:encoded')


class CategoryEntriesFeed(Feed):
    feed_type = RichExtendedRssFeed

    def get_object(self, request, category_slug):
        valid_slugs = [choice[0] for choice in Article.CATEGORY_CHOICES]
        if category_slug not in valid_slugs:
            raise Http404("Category channel does not exist")
        return category_slug

    def title(self, obj):
        return f"IT Subsections Repository: {obj.replace('-', ' ').title()}"

    def link(self, obj):
        return f"/rss/{obj}/"

    def description(self, obj):
        return f"Real-time syndication tracking engine updates for the {obj} development environment."

    def ttl(self, obj):
        return "60"

    def items(self, obj):
        """
        Queries your database backend. If no entries are returned here,
        the resulting XML payload will contain 0 item nodes.
        """
        return Article.objects.filter(category_slug=obj).order_by('-created_at')[:15]

    def item_title(self, item):
        return item.title

    def item_link(self, item):
        return item.get_absolute_url()

    def item_description(self, item):
        """Standard summary snippet previewing data parameters."""
        clean_text = item.text.replace('[RSS_FEED_PLACEHOLDER]', '').replace('[SOCIAL_SHARE_PLACEHOLDER]', '')
        if len(clean_text) > 250:
            return clean_text[:250].strip() + '...'
        return clean_text.strip()

    def item_pubdate(self, item):
        return item.last_updated

    def item_categories(self, item):
        """
        Dynamically extracts tags from database storage if present;
        otherwise, falls back to structural arrays matching your frontend JS layout.
        """
        # 1. Attempt to extract custom item tags straight out of the database text field
        match = re.search(r"", item.text)
        if match:
            # Splits "DevOps,Security Testing" back into ['DevOps', 'Security Testing']
            extracted_tags = [tag.strip() for tag in match.group(1).split(",") if tag.strip()]
            return extracted_tags

        # 2. Hardcoded fallback mapping framework if database fields lack the tag signature
        readable_category = item.get_category_slug_display()

        if item.category_slug == 'architecture':
            return [readable_category, "DevOps", "Engineering Management", "Code Quality", "Architecture"]

        return [readable_category, "Engineering Logs"]

    def item_extra_kwargs(self, item):
        """Compiles long text metadata for the custom namespace handler."""
        clean_full_text = item.text.replace('[RSS_FEED_PLACEHOLDER]', '').replace('[SOCIAL_SHARE_PLACEHOLDER]', '')
        return {
            'content_encoded': clean_full_text.strip()
        }



from ads.models import Article
from ads.forms import ArticleCreateForm

@login_required
def article_create(request):
    """
    Dedicated functional gateway processing technical documentation items.
    """
    if request.method == 'POST':
        form = ArticleCreateForm(request.POST, request.FILES)
        # Note: We dropped the AdImageFormset since structural charts are processed natively inside Markdown blocks or text fields now.
        if form.is_valid():
            article = form.save(commit=False)
            article.owner = request.user
            article.save()
            return redirect('ads:all')
    else:
        form = ArticleCreateForm()

    return render(request, 'ads/article_form.html', {'form': form})






import os
import secrets
import base64
import mimetypes
from django.conf import settings
from django.http import HttpResponse, Http404

def fake_s3_access_denied(request, filename=None):
    if filename:
        filename = filename.lstrip('/')

    # 🌟 CRITICAL FIX: Bypass referer check for the stylesheet itself & essential assets
    is_stylesheet = filename and (
        filename == "s3_error_style.xsl" or
        filename == "favicon.ico"
    )

    # 1. Capture the incoming browser referer header
    referer = request.META.get('HTTP_REFERER', '')
    allowed_domain = "technoengineering.pythonanywhere.com"

    # Verify if the request is embedded inside your own site pages
    is_valid_internal_request = is_stylesheet or (
        referer and (
            allowed_domain in referer or
            "127.0.0.1" in referer or
            "localhost" in referer
        )
    )

    # 2. INTERNAL LOADING: Serve the real files to your actual web pages
    if is_valid_internal_request:
        file_path = None

        # Look directly in STATIC_ROOT (Production)
        if settings.STATIC_ROOT:
            possible_path = os.path.join(settings.STATIC_ROOT, filename)
            if os.path.exists(possible_path):
                file_path = possible_path

        # Fallback: Scan through development paths
        if not file_path and hasattr(settings, 'STATICFILES_DIRS'):
            for directory in settings.STATICFILES_DIRS:
                possible_path = os.path.join(directory, filename)
                if os.path.exists(possible_path):
                    file_path = possible_path
                    break

        # If the file exists on the server, serve it seamlessly
        if file_path and os.path.exists(file_path):
            with open(file_path, 'rb') as f:
                content_type, _ = mimetypes.guess_type(file_path)
                return HttpResponse(f.read(), content_type=content_type or 'application/octet-stream')

        # If your site requested it but the file is physically missing from your folders
        raise Http404(f"File '{filename}' does not exist anywhere in your static directories.")

    # =========================================================================
    # 3. DIRECT URL ACCESS PROTECTION: Serve the AWS XML Error Page
    # =========================================================================
    random_request_id = ''.join(secrets.choice('ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789') for _ in range(16))
    random_bytes = secrets.token_bytes(48)
    random_host_id = base64.b64encode(random_bytes).decode('utf-8')

    # Extract just the base name for clean error messages
    clean_display_name = os.path.basename(filename) if filename else "unknown"

    xml_content = f"""<?xml version="1.0" encoding="UTF-8"?>
<?xml-stylesheet type="text/xsl" href="/static/s3_error_style.xsl"?>
<Error>
    <Code>AccessDenied</Code>
    <Message>Access Denied to file: {clean_display_name}</Message>
    <RequestId>{random_request_id}</RequestId>
    <HostId>{random_host_id}</HostId>
</Error>""".strip()

    return HttpResponse(xml_content, content_type="application/xml", status=403)

# =====================================================================
# 1. TRAFFIC TRACKING CONFIGURATION & UTILITY
# =====================================================================

EXCLUDED_IPS = [
    '176.111.180.94',  # Your IP Address
    '127.0.0.1',       # Localhost for local testing
]

def log_visitor_traffic(request):
    """Helper function to log traffic while filtering out your specific IP."""
    # Check for proxies/load balancers, otherwise fallback to REMOTE_ADDR
    x_forwarded_for = request.META.get('HTTP_X_FORWARDED_FOR')
    if x_forwarded_for:
        ip = x_forwarded_for.split(',')[0].strip()
    else:
        ip = request.META.get('REMOTE_ADDR')

    # If the user's IP matches your blocked list, exit without saving
    if ip in EXCLUDED_IPS:
        return

    # Generate a session key if it doesn't exist yet
    if not request.session.session_key:
        request.session.create()
    session_key = request.session.session_key

    # Save to VisitorLog if this session hasn't been logged yet
    VisitorLog.objects.get_or_create(
        ip_address=ip,
        session_key=session_key
    )


from django.shortcuts import render, get_object_or_404, redirect
from django.views.generic import TemplateView
from .models import Category, Ad

class CategoryDetailtwoView(TemplateView):
    def get(self, request, category_path, *args, **kwargs):
        # 1. Parse slugs to find the final leaf node segment
        slug_list = [slug for slug in category_path.strip('/').split('/') if slug]

        if not slug_list:
            return redirect('ads:browse') # Fallback if empty

        target_slug = slug_list[-1]

        # 2. FIXED CHECK: Intercept if it's a product instead of a category
        if not Category.objects.filter(slug=target_slug).exists():
                    product = Ad.objects.filter(slug=target_slug).first()
                    if product:
                        # Use your existing absolute product layout template
                        return render(request, 'ads/ad_detail.html', {
                            'ad': product,  # Notice your ad_detail template uses 'ad' instead of 'product'
                        })

        # 3. Standard Category processing if it's a valid category folder
        current_category = get_object_or_404(Category, slug=target_slug)

        if hasattr(current_category, 'children'):
            subcategories = current_category.children.all().order_by('name')
        else:
            subcategories = current_category.subcategory_set.all().order_by('name')

        # 4. Context Setup
        context = {
            'category': current_category,
            'subcategories': subcategories,
            'category_path': category_path.strip('/'),
        }

        # 5. Routing template dispatch block
        if subcategories.exists():
            return render(request, 'ads/category_products.html', context)
        else:
            # Safely probe ad_set (Django default fallback for ForeignKey fields)
            if hasattr(current_category, 'ads'):
                context['ads'] = current_category.ads.all()
            elif hasattr(current_category, 'ad_set'):
                context['ads'] = current_category.ad_set.all()
            else:
                context['ads'] = Ad.objects.filter(category_id=current_category.id)

            return render(request, 'ads/ad_list.html', context)


def product_detail(request, category_path, product_slug):
    """Fallback handler view if hit directly"""
    product = get_object_or_404(Ad, slug=product_slug)
    return render(request, 'ads/microservices_peculiarities.html', {
        'product': product,
    })
