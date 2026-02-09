

CREATE FUNCTION [dbo].[Beta_Requirement_RelatedSkill_For_Marketing]
(
    @RequirementID INT
	,@SkillSet VARCHAR(50)
)
RETURNS VarChar(MAX)
AS
BEGIN
	
	DECLARE @html nvarchar(max)='', @table nvarchar(max),@row varchar(max);
	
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

					SELECT @table=STUFF((SELECT ' ' + CASE WHEN SST.RelatedSkill IS NOT NULL THEN REPLACE(@row,'#Skill#',SST.RelatedSkill) ELSE '' END
					FROM  RequirementMaster RM  WITH (NOLOCK)
					INNER JOIN RequirementSkillSet RSS WITH (NOLOCK) ON RM.RequirementID = RSS.RequirementID 
					INNER JOIN SkillSet SS WITH (NOLOCK) ON RSS.SkillSetID = SS.SkillSetID 
					INNER JOIN SkillSetTxn SST WITH (NOLOCK) ON SS.SkillSetID = SST.SkillSetID 
					WHERE RM.RequirementID=_out.RequirementID
					AND CONTAINS(SS.SkillSetName, @SkillSet)					
			FOR XML PATH(''), TYPE).value('.','NVARCHAR(MAX)'),1,0,' ') 
		FROM RequirementMaster _out 
		where _out.RequirementID=@RequirementID
		SET @html = @html + @table + CHAR(10) + 
			N'</tbody>'		
	RETURN isnull(@html,'')
END

GO

