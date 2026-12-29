from unittest.mock import patch

from django.test import TestCase
from django.utils import timezone

from atlas.apiutils import candidateddcApi
from atlas.models import AtlasDetectionsddc, AtlasDiffObjects, AtlasMetadataddc


class TestObjectPhotometry(TestCase):
    def setUp(self):
        self.obj = AtlasDiffObjects.objects.create(
            id=1, detection_id_id=1, ra=46.73, dec=-11.98, htm16id=1, date_inserted=timezone.now(),
        )
        self.exposure = AtlasMetadataddc.objects.create(
            id=1, obs='04a60993o0517c', mjd=60993.24, filt='c', date_inserted=timezone.now(),
        )

    def add_detection(self, det_id, dup):
        AtlasDetectionsddc.objects.create(
            id=det_id, atlas_object_id=self.obj, atlas_metadata_id=self.exposure,
            det_id=det_id, ra=self.obj.ra, dec=self.obj.dec, dup=dup, date_inserted=timezone.now(),
        )

    @patch('gkutils.commonutils.coneSearchHTMWithExtraWhereClause', return_value=('', []))
    def test_keep_only_the_primary_detection(self, cone_search):
        self.add_detection(1, -1)
        self.add_detection(2, 1)
        data = candidateddcApi(None, self.obj.id)
        self.assertEqual([point['dup'] for point in data['lc']], [1])

    @patch('gkutils.commonutils.coneSearchHTMWithExtraWhereClause')
    def test_duplicate_does_not_become_a_non_detection(self, cone_search):
        self.add_detection(1, -1)
        # The object is 36 arcseconds from the centre of this exposure.
        field = {
            'id': self.exposure.id, 'obs': self.exposure.obs,
            'ra': self.obj.ra, 'dec': self.obj.dec + 0.01,
        }
        cone_search.return_value = ('', [(36, field)])
        data = candidateddcApi(None, self.obj.id)
        self.assertEqual(data['lc'], [])
        self.assertEqual(data['lcnondets'], [])
