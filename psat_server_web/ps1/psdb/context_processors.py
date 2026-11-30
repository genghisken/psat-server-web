from django.conf import settings


# 2026-11-30 KWS/Claude New setting for CDS and non-CDS mirrors of Aladin data.
def aladin(request):
    return {'ALADIN_NO_CDS': getattr(settings, 'ALADIN_NO_CDS', False)}
