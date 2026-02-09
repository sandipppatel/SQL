
  
CREATE PROCEDURE [Usp_SC_BeelineJobPostings_IsExist]                 
-- =============================================                 
-- Author  : Haresh Kyada               
-- Create date : 02/24/2025                
-- Description :This stored procedure checks whether a job posting exists in the BeelineJobPostings based on the @JobUid ,The procedure accepts these parameters and returns a flag (IsExist) indicating whether the specified job posting already exists in the database. This helps in preventing duplicate job entries when importing job data..              
           
-- =============================================                 
@JobUid VARCHAR(255) = NULL,
@ClientJobCode VARCHAR(200)=NULL
AS                 
BEGIN                 
	BEGIN TRY     
		DECLARE @ID INT=0
		IF EXISTS(select 1 from BeelineJobPostings WITH(NOLOCK) WHERE JobUid=@JobUid)
			BEGIN
				SET @ID=1
			END
		
		DECLARE @RequirementID INT=0  
		SELECT @RequirementID=RequirementID FROM requirementMaster WITH(NOLOCK)   
		WHERE LTRIM(RTRIM(clientjobcode))=@ClientJobcode
		IF(@ID>0 OR @RequirementID>0)
			BEGIN
				SET @ID=1
				SELECT @ID     
			END
		ELSE
			BEGIN
				SET @ID=0
				SELECT @ID 
			END
	END TRY                 
	BEGIN CATCH                 
		EXEC dbo.Usperrorhandling;                 
	END CATCH;                 
END;

GO

