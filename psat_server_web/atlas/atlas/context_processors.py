from django.conf import settings


# 2026-11-30 KWS/Claude New setting for using Aladin with no CDS mirrors.
def aladin(request):
    return {'ALADIN_NO_CDS': getattr(settings, 'ALADIN_NO_CDS', False)}
