
import '../route_paths.dart';
import 'compliance_config.dart';
import 'form_models.dart';

const _privacyLink = 'Read the GDPR Compliance statement';

const _anonYes = 'Yes, keep me anonymous';
const _anonNo = 'No, you may contact me';

bool _contactNeeded(Values v, Set<String> c) => v['anonymous'] == _anonNo;
bool _followUpNeedsEmail(Values v, Set<String> c) => c.contains('follow_up');

final inquirySpec = FormSpec(
  id: 'inquiry_form',
  route: Routes.inquiryForm,
  title: 'Inquiry Form',
  subtitle: 'ASK US ABOUT PRODUCTS, LICENSING OR SUPPORT',
  refPrefix: 'INQ',
  intro: 'Use this form for product, pricing, partnership and support questions. '
      'Fields marked * are required.',
  disclosures: [
    ('Controller', '$kControllerName decides why and how the data in this form is processed.'),
    ('Purpose and legal basis',
        'To answer your inquiry. Legal basis: steps requested by you before a contract (Art. 6(1)(b) GDPR) '
            'and our legitimate interest in answering business questions (Art. 6(1)(f) GDPR).'),
    ('Optional marketing',
        'Product updates are only sent if you tick the optional box below (opt-in, consent under Art. 6(1)(a) GDPR '
            'and the ePrivacy rules). You can withdraw it at any time with the Opt-Out Form.'),
    ('Your rights',
        'Access, rectification, erasure, restriction, portability and objection under Arts. 15-21 GDPR, and the '
            'right to lodge a complaint with a supervisory authority. California residents have the rights to know, '
            'delete, correct and opt out of sale or sharing under the CCPA/CPRA. We do not sell or share '
            'the data in this form for cross-context behavioural advertising.'),
  ],
  fields: [
    const FieldSpec(id: 'name', label: 'Full name', required: true, minLength: 2, maxLength: 120),
    const FieldSpec(id: 'email', label: 'Email address', kind: FieldKind.email, required: true, maxLength: 254),
    const FieldSpec(id: 'organisation', label: 'Organisation', maxLength: 120, helper: 'Optional.'),
    const FieldSpec(
        id: 'phone', label: 'Phone number', kind: FieldKind.phone, maxLength: 30, helper: 'Optional. Example: +49 30 1234567'),
    const FieldSpec(
      id: 'topic',
      label: 'Topic',
      kind: FieldKind.choice,
      required: true,
      options: ['Product information', 'Pricing and licensing', 'Technical support', 'Partnership', 'Press and media', 'Other'],
    ),
    const FieldSpec(
      id: 'preferred_contact',
      label: 'Preferred way to reply',
      kind: FieldKind.choice,
      required: true,
      options: ['Email', 'Phone'],
    ),
    const FieldSpec(
        id: 'message', label: 'Your message', kind: FieldKind.multiline, required: true, minLength: 20, maxLength: 2000),
  ],
  consents: const [
    ConsentSpec(
      id: 'privacy',
      text: 'I have read how my data is used and agree that it is processed to answer this inquiry.',
      linkLabel: _privacyLink,
      linkRoute: Routes.gdprCompliance,
    ),
    ConsentSpec(
      id: 'marketing',
      required: false,
      text: 'Optional: I would like to receive product updates by email. I can withdraw this at any time.',
    ),
  ],
  submitLabel: 'Send inquiry',
);

final concernSpec = FormSpec(
  id: 'concern_form',
  route: Routes.concernForm,
  title: 'Concern Form',
  subtitle: 'REPORT A COMPLIANCE, SECURITY OR ETHICS CONCERN',
  refPrefix: 'CON',
  intro: 'Report a suspected breach of law, a data-protection or security problem, or a conduct concern. '
      'You may report anonymously. Fields marked * are required.',
  disclosures: [
    ('Confidentiality and protection',
        'Reports are handled in confidence and your identity is not shared beyond those who must handle the report. '
            'Retaliation against people who report in good faith is not acceptable. In the EU, Directive (EU) 2019/1937 '
            'protects reporting persons; in the US, federal and state whistleblower laws (for example SOX and Dodd-Frank) can apply.'),
    ('What to expect',
        'Under Directive (EU) 2019/1937, internal reporting channels must acknowledge a report within seven days and '
            'give feedback within three months. Keep the reference number you receive after submitting.'),
    ('Legal basis',
        'Handling reports is needed to comply with legal obligations and for our legitimate interest in detecting and '
            'preventing misconduct (Art. 6(1)(c) and (f) GDPR). Only give the personal data that is needed.'),
    ('Other channels',
        'You can also contact a data-protection supervisory authority ($kEdpbMembersUrl) or, in the US, the '
            'relevant regulator or state attorney general ($kFtcComplaintUrl).'),
  ],
  fields: [
    const FieldSpec(
      id: 'concern_type',
      label: 'Type of concern',
      kind: FieldKind.choice,
      required: true,
      options: [
        'Data protection or privacy',
        'Security vulnerability',
        'Legal or regulatory breach',
        'Ethics or conduct',
        'Accessibility',
        'Content or intellectual property',
        'Other',
      ],
    ),
    const FieldSpec(
        id: 'occurred_on',
        label: 'Date it happened',
        kind: FieldKind.date,
        maxLength: 10,
        hint: 'YYYY-MM-DD',
        helper: 'Optional. Use YYYY-MM-DD. The date cannot be in the future.'),
    const FieldSpec(
        id: 'description',
        label: 'What happened',
        kind: FieldKind.multiline,
        required: true,
        minLength: 30,
        maxLength: 4000,
        helper: 'Describe facts, not opinions. Do not include passwords or special-category data.'),
    const FieldSpec(id: 'affected', label: 'Product or digits affected', maxLength: 200, helper: 'Optional.'),
    const FieldSpec(
      id: 'anonymous',
      label: 'Do you want to stay anonymous?',
      kind: FieldKind.choice,
      required: true,
      options: [_anonYes, _anonNo],
    ),
    FieldSpec(
        id: 'name',
        label: 'Your name',
        requiredWhen: _contactNeeded,
        maxLength: 120,
        helper: 'Required only if you choose to be contacted.'),
    FieldSpec(
        id: 'email',
        label: 'Your email address',
        kind: FieldKind.email,
        requiredWhen: _contactNeeded,
        maxLength: 254,
        helper: 'Required only if you choose to be contacted.'),
  ],
  consents: const [
    ConsentSpec(
      id: 'good_faith',
      text: 'I confirm that I am making this report in good faith and that it is true to the best of my knowledge.',
    ),
    ConsentSpec(
      id: 'privacy',
      text: 'I have read how my data is used and agree that it is processed to handle this report.',
      linkLabel: _privacyLink,
      linkRoute: Routes.gdprCompliance,
    ),
  ],
  submitLabel: 'Submit concern',
);

final optOutSpec = FormSpec(
  id: 'opt_out_form',
  route: Routes.optOutForm,
  title: 'Opt-Out Form',
  subtitle: 'OPT OUT, WITHDRAW CONSENT OR EXERCISE PRIVACY RIGHTS',
  refPrefix: 'OPT',
  intro: 'Use this form to opt out of the sale or sharing of personal information, targeted advertising and '
      'marketing, to limit sensitive data use, to withdraw consent, or to ask for deletion. Fields marked * are required.',
  disclosures: [
    ('Your rights',
        'EU and UK: object to processing and direct marketing (Art. 21 GDPR), withdraw consent at any time '
            '(Art. 7(3)), request erasure (Art. 17). US: opt out of sale or sharing of personal information and of '
            'targeted advertising, and limit use of sensitive personal information (CCPA/CPRA and other state privacy laws).'),
    ('Response times',
        'We respond to GDPR requests within one month (Art. 12(3), extendable by two further months for complex requests). '
            'Under the CCPA regulations, opt-out requests are honoured as soon as feasibly possible and no later than '
            '15 business days; other CCPA requests are answered within 45 days.'),
    ('No discrimination',
        'You will not receive different service or pricing for exercising these rights, except where the law allows it.'),
    ('Verification',
        'We only use the details you give here to find your records and to confirm your identity. For deletion we may '
            'ask for more information. An authorised agent must confirm they act for you.'),
  ],
  fields: [
    const FieldSpec(id: 'name', label: 'Full name', required: true, minLength: 2, maxLength: 120),
    const FieldSpec(
        id: 'email',
        label: 'Email address',
        kind: FieldKind.email,
        required: true,
        maxLength: 254,
        helper: 'Use the address linked to your records.'),
    const FieldSpec(id: 'phone', label: 'Phone number', kind: FieldKind.phone, maxLength: 30, helper: 'Optional.'),
    const FieldSpec(
      id: 'jurisdiction',
      label: 'Where do you live?',
      kind: FieldKind.choice,
      required: true,
      options: ['European Economic Area', 'United Kingdom', 'California, US', 'Other US state', 'Elsewhere'],
    ),
    const FieldSpec(
      id: 'requests',
      label: 'What do you want to do?',
      kind: FieldKind.multiChoice,
      required: true,
      options: [
        'Opt out of sale or sharing of my personal information',
        'Opt out of targeted advertising and profiling',
        'Limit use of my sensitive personal information',
        'Unsubscribe from marketing email',
        'Withdraw a consent I gave earlier',
        'Delete my personal data',
      ],
      helper: 'Select all that apply.',
    ),
    const FieldSpec(
        id: 'details',
        label: 'Anything else we should know',
        kind: FieldKind.multiline,
        maxLength: 1000,
        helper: 'Optional.'),
  ],
  consents: const [
    ConsentSpec(
      id: 'identity',
      text: 'I declare that I am the person these requests are about, or an authorised agent acting for them, and that the details above are accurate.',
    ),
    ConsentSpec(
      id: 'privacy',
      text: 'I have read how my data is used and agree that it is processed to handle this request.',
      linkLabel: _privacyLink,
      linkRoute: Routes.gdprCompliance,
    ),
  ],
  submitLabel: 'Submit request',
);

final gdprFeedbackSpec = FormSpec(
  id: 'gdpr_feedback',
  route: Routes.gdprFeedback,
  title: 'GDPR Feedback',
  subtitle: 'TELL US HOW WE HANDLE YOUR DATA',
  refPrefix: 'GDF',
  intro: 'Tell us what works and what does not in our privacy notices, consent choices and rights handling. '
      'Fields marked * are required. To exercise a right, use the Opt-Out Form instead.',
  disclosures: [
    ('Purpose and legal basis',
        'To review and improve our data-protection practice. Legal basis: your consent (Art. 6(1)(a) GDPR), '
            'which you can withdraw at any time.'),
    ('Follow-up',
        'We only contact you about your feedback if you tick the optional follow-up box and give an email address.'),
    ('Complaints',
        'You have the right to lodge a complaint with a supervisory authority (Art. 77 GDPR): $kEdpbMembersUrl. '
            'In the US you can contact the FTC ($kFtcComplaintUrl) or your state attorney general.'),
  ],
  fields: [
    const FieldSpec(
      id: 'topic',
      label: 'What is your feedback about?',
      kind: FieldKind.choice,
      required: true,
      options: [
        'Privacy notice clarity',
        'Consent and cookie choices',
        'How rights requests are handled',
        'Security measures',
        'International data transfers',
        'Something we do well',
        'Other',
      ],
    ),
    const FieldSpec(
      id: 'rating',
      label: 'How well do we protect your data?',
      kind: FieldKind.choice,
      required: true,
      options: ['1 - Very poor', '2 - Poor', '3 - Fair', '4 - Good', '5 - Excellent'],
    ),
    const FieldSpec(
        id: 'message',
        label: 'Your feedback',
        kind: FieldKind.multiline,
        required: true,
        minLength: 10,
        maxLength: 2000,
        helper: 'Do not include sensitive personal data.'),
    FieldSpec(
        id: 'email',
        label: 'Email address',
        kind: FieldKind.email,
        requiredWhen: _followUpNeedsEmail,
        maxLength: 254,
        helper: 'Required only if you want a follow-up.'),
  ],
  consents: const [
    ConsentSpec(
      id: 'privacy',
      text: 'I have read how my data is used and agree that my feedback is processed to improve data protection.',
      linkLabel: _privacyLink,
      linkRoute: Routes.gdprCompliance,
    ),
    ConsentSpec(
      id: 'follow_up',
      required: false,
      text: 'Optional: you may contact me about this feedback.',
    ),
  ],
  submitLabel: 'Send feedback',
);

final allFormSpecs = [inquirySpec, concernSpec, optOutSpec, gdprFeedbackSpec];
