CREATE PROCEDURE [USP_ML_Get_ImportedRequirement] 

/*
Author		 : Sandip Patel & Mehul
Created On	 : 18/Aug/2021
Description	 : Fecth ImportedRequirement
Parameters	 : EXEC [USP_ML_Get_ImportedRequirement]   4
DECLARE 
*/
@ImportedRequirementsFileID INT = 0
AS
     BEGIN
         BEGIN TRY
            SET NOCOUNT ON;

			SELECT  JTM.JobTitleText, JobDescription, StateName, CityName, 
				SkillName  = (SELECT STUFF( (SELECT DISTINCT ','+SkillName from SkillMaster SM WITH(NOLOCK) WHERE  charindex(' '+Rtrim(Ltrim(sm.Skillname))+',' , JobDescription) > 1 or charindex(' '+Rtrim(Ltrim(sm.Skillname))+' ' , JobDescription) > 1  for XML PATH('')),1,1,''))
			FROM ImportedRequirement IR WITH(NOLOCK) INNER JOIN 
				JobTitleMaster JTM  WITH(NOLOCK) ON IR.JobtitleID = JTM.JobtitleID 
				INNER JOIN StateMaster SM WITH(NOLOCK) ON SM.StateID = IR.StateID
				INNER JOIN CityMaster CM WITH(NOLOCK) ON Cm.CityID = IR.Cityid 
			WHERE ImportedRequirementsFileID = @ImportedRequirementsFileID

            SET NOCOUNT OFF;
         END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;
         END CATCH;
     END;

GO

