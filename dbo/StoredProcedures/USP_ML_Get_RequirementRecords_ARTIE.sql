
CREATE PROCEDURE [USP_ML_Get_RequirementRecords_ARTIE] 
/*
Author		 : Anugrah
Updated On	 : 10/12/2022 
Description	 : Fetch records for Requirement
Parameters	 : exec [USP_ML_Get_RequirementRecords_ARTIE]  66535
--==============================================
--Change History
--Sr,No         Name               Date              CAB ID/Reason                       Changes 
-- 1)         Sunil Jadhav       12 Oct 2023         AI team Request       Changed SkillSource table link to AiDataLake Database 
-- 2)         Sunil Jadhav       03 july 2023        Ai team reqest              Getting Null requirementskills, Added If Condition 
-- ============================================= 
*/
--DECLARE
@RequirementID INT = 0
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
             Declare @List varchar(max), @sql nvarchar(max)

			IF Exists (SELECT 1 from requirementskills WHERE RequirementID=@RequirementID )
			BEGIN
			Select top 1 @List = coalesce(@List + ',','')  + SkillParsedID ----SkillsAddedID  
			From requirementskills Where RequirementID = @RequirementID

			set @sql = '
			 SELECT RM.RequirementId, 
					jm.JobTitleText, 
					RM.RequirementJobDescription AS RequirementJobDescription, 
					SkillName = STUFF( (SELECT '', '' + Skills
					FROM [SkillSource]
					WHERE SkillSourceID IN ('+ REPLACE(REPLACE(@List,'[',''),']','') + ') for XML PATH('''') ),1,1,'''')
					FROM RequirementMaster RM WITH(NOLOCK) 
					INNER JOIN JobTitleMaster JM WITH(NOLOCk) ON jm.JobTitleID = Rm.JobTitleID 
					WHERE RM.RequirementID = '+ CAST(@RequirementID AS VARCHAR)

			--print @sql
			EXEC(@sql)
			--SELECT @sql
		END        
             SET NOCOUNT OFF;
         END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;
         END CATCH;
     END;

GO

