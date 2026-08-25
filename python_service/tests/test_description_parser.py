from __future__ import annotations

from app.services.description_parser import parse_description

REAL_WORLD_DESCRIPTION = (
    "<div>رقم الحيازة: 919,     عدد القطع في الحيازة: 1,<br></div>"
    "<div>اسم المالك: جمال ابراهيم محمد سعده,<br></div>"
    "<div>اسم الحائز: جمال ابراهيم محمد سعده,<br></div>"
    "<div>الرقم القومي: 25503121200194,<br></div>"
    "<div>اسم الجمعية: شنشا-الائتمان الزراعي,<br></div>"
    "<div>اسم الحوض: القصير,<br></div>"
    "<div>رقم الأرض: 15341248,<br></div>"
    "<div>فدان: 0,     قيراط: 5,   سهم: 0,<br></div>"
    "<div>المساحة بالمتر: 875.15,<br></div>"
    "<div>نوع الزرع: ذرة,   نوع الائتمان: هذه الأرض تابعة لهيئة الأوقاف المصرية,<br></div>"
    "<div>ملاحظات: -,<br></div>"
)


def test_parses_html_wrapped_comma_separated_description():
    result = parse_description(REAL_WORLD_DESCRIPTION)

    fields = result["fields"]
    assert fields["holding_number"] == "919"
    assert fields["owner_name"] == "جمال ابراهيم محمد سعده"
    assert fields["national_id"] == "25503121200194"
    assert fields["association_name"] == "شنشا-الائتمان الزراعي"
    assert fields["basin_name"] == "القصير"
    assert fields["land_number"] == "15341248"
    assert fields["feddan"] == "0"
    assert fields["qirat"] == "5"
    assert fields["sahm"] == "0"
    assert fields["area"] == "875.15"
    assert fields["crop_type"] == "ذرة"
    assert fields["credit_type"] == "هذه الأرض تابعة لهيئة الأوقاف المصرية"
    assert result["has_description"] is True


def test_empty_description():
    result = parse_description("")
    assert result["has_description"] is False
    assert result["fields"] == {}
