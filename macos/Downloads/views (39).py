import os
import json
from django.conf import settings
from django.views.generic import ListView, TemplateView
from .models import Ad

# Basic Index View
class AdListView(ListView):
    model = Ad
    template_name = 'ad_list.html'
    context_object_name = 'ad_list'

# Notebook Dashboard View
class AutoMatrixDashboardView(TemplateView):
    template_name = 'govsim/auto_matrix_dashboard.html'

    def get_context_data(self, **kwargs):
        context = super().get_context_data(**kwargs)
        notebooks_data = []

        nb_files = [
            {'title': '01_vehicleClassificationTrafficPrediction.ipynb', 'type': 'Traffic Prediction Notebook'},
            {'title': '02_vehicleClassificationDeepLearing.ipynb', 'type': 'Deep Learning Notebook'},
            {'title': '03_trafficSpeedPredictionTimeSeries.ipynb', 'type': 'Time Series Analysis'},
            {'title': '04_trafficSpeedPredictionDeepLearning.ipynb', 'type': 'Deep Learning Notebook'},
            {'title': '05_3dMeshCars.ipynb', 'type': '3D Mesh Processing Notebook'}
        ]

        for item in nb_files:
            file_path = os.path.join(settings.BASE_DIR, 'static', item['title'])
            outputs_collected = []

            try:
                if os.path.exists(file_path):
                    with open(file_path, 'r', encoding='utf-8') as f:
                        nb_content = json.load(f)
                        for cell in nb_content.get('cells', []):
                            if cell.get('cell_type') == 'code':
                                for output in cell.get('outputs', []):

                                    # 1. Capture standard text output
                                    if 'text' in output:
                                        outputs_collected.append({
                                            'type': 'text',
                                            'content': "".join(output['text'])
                                        })

                                    # 2. Capture rich data (text/plain, images, etc.)
                                    elif 'data' in output:
                                        data = output['data']

                                        # Check for PNG images
                                        if 'image/png' in data:
                                            img_str = "".join(data['image/png']).strip()
                                            outputs_collected.append({
                                                'type': 'image',
                                                'content': f"data:image/png;base64,{img_str}"
                                            })
                                        # Check for JPEG images
                                        elif 'image/jpeg' in data:
                                            img_str = "".join(data['image/jpeg']).strip()
                                            outputs_collected.append({
                                                'type': 'image',
                                                'content': f"data:image/jpeg;base64,{img_str}"
                                            })
                                        # Fallback to plain text output representation
                                        elif 'text/plain' in data:
                                            outputs_collected.append({
                                                'type': 'text',
                                                'content': "".join(data['text/plain'])
                                            })
                else:
                    outputs_collected = [{'type': 'text', 'content': f"File not found on server at: {file_path}"}]
            except Exception as e:
                outputs_collected = [{'type': 'text', 'content': f"Error parsing notebook execution logs: {str(e)}"}]

            notebooks_data.append({
                'title': item['title'],
                'type': item['type'],
                'date': '2026',
                'outputs': outputs_collected if outputs_collected else [{'type': 'text', 'content': 'No execution outputs found in notebook cells.'}]
            })

        context['notebooks_data'] = notebooks_data
        return context

from .models import TrafficEvent

def traffic_list(request):
    severity_filter = request.GET.get('severity', '')
    events = TrafficEvent.objects.all().order_by('-timestamp')
    if severity_filter:
        events = events.filter(severity=severity_filter)

    paginator = Paginator(events, 25)
    page_obj = paginator.get_page(request.GET.get('page', 1))

    return render(request, 'traffic/traffic_list.html', {
        'page_obj': page_obj,
        'severities': TrafficEvent.objects.values_list('severity', flat=True).distinct(),
        'selected_severity': severity_filter,
    })

def traffic_data_api(request):
    """JSON endpoint for JS-driven charts/filters."""
    events = TrafficEvent.objects.all().order_by('-timestamp')[:500]
    data = list(events.values('timestamp', 'severity', 'weather_condition', 'latitude', 'longitude'))
    return JsonResponse({'events': data}, safe=False)