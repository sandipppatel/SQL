
CREATE FUNCTION [dbo].[Beta_Requirement_Skill_For_Marketing_old]
(
    @RequirementID INT
	,@ViewID INT
)
RETURNS VarChar(MAX)
AS
BEGIN
	
	DECLARE @html nvarchar(max)='', @table nvarchar(max),@row varchar(max);
	IF EXISTS (SELECT 1 FROM RequirementSkill WHERE RequirementID=@RequirementID)
		BEGIN
			IF @ViewID=31
				BEGIN
					SET @html ='<ul style="list-style-type:disc">'
					SET @row ='<li>'
					  +N'#Skill#'
					  +N'</li>'			  
					SELECT @table = CASE WHEN MandatorySkill1 IS NOT NULL THEN REPLACE(@row,'#Skill#',MandatorySkill1) ELSE '' END
								   +CASE WHEN MandatorySkill2 IS NOT NULL THEN REPLACE(@row,'#Skill#',MandatorySkill2) ELSE '' END
								   +CASE WHEN MandatorySkill3 IS NOT NULL THEN REPLACE(@row,'#Skill#',MandatorySkill3) ELSE '' END
								   +CASE WHEN MandatorySkill4 IS NOT NULL THEN REPLACE(@row,'#Skill#',MandatorySkill4) ELSE '' END
					FROM RequirementSkill AS PRD
						WHERE RequirementID=@RequirementID
			
					SET @html = @html + @table + CHAR(10) + 
								N'</ul>'
				END
			ELSE
				BEGIN
					SET @html ='<table cellspacing="2" cellpadding="4" style="border-collapse: collapse; border: 1px solid #808080;">'
						+N'<tbody>'
						+N'<tr>'
						+N'<th style="text-align:left;border: 1px solid #808080;">'
						+N'<span style="text-align:left; font-family: Arial, Helvetica, sans-serif; color: #606062; line-height: 28px">Skill</span></th>'
						+N'<th style="border: 1px solid #808080;">'
						+N'<span style="font-family: Arial, Helvetica, sans-serif; color: #606062; line-height: 28px">Year of experience </span></th>'
						+N'<th style="border: 1px solid #808080;">'
						+N'<span style="font-family: Arial, Helvetica, sans-serif; color: #606062; line-height: 28px">How it was used?</span></th>'
						+N'</tr>'

					SET @row ='<tr style="border: 1px solid #808080;"><td style="border: 1px solid #808080;">'
					  +N'<span style="font-family: Arial, Helvetica, sans-serif; color: #606062; line-height: 28px">'
					  +N'#Skill#'
					  +N'</span></td>'
					  +N'<td style="border: 1px solid #808080;">&nbsp;</td>'
					  +N'<td style="border: 1px solid #808080;">&nbsp;</td>'
					  +N'</tr>'

					SELECT @table = CASE WHEN MandatorySkill1 IS NOT NULL THEN REPLACE(@row,'#Skill#',MandatorySkill1) ELSE '' END
								   +CASE WHEN MandatorySkill2 IS NOT NULL THEN REPLACE(@row,'#Skill#',MandatorySkill2) ELSE '' END
								   +CASE WHEN MandatorySkill3 IS NOT NULL THEN REPLACE(@row,'#Skill#',MandatorySkill3) ELSE '' END
								   +CASE WHEN MandatorySkill4 IS NOT NULL THEN REPLACE(@row,'#Skill#',MandatorySkill4) ELSE '' END
					FROM RequirementSkill AS PRD
						WHERE RequirementID=@RequirementID

					SET @html = @html + @table + CHAR(10) + 
						N'</tbody>'+
						N'</table>';
				END
		END
RETURN @html
END

GO

