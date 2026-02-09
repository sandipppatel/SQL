CREATE PROCEDURE [USP_ML_GetBasicDetail_JobCollection]
/*
---- =============================================
---- Author:		Sandip Patel
---- Create date:	27 May 2021
---- Description:	To get direct jobs by passing job Collection ID for ML
---- EXEC DBO.[USP_ML_GetBasicDetail_JobCollection] 'Direct Employer','JPMorgan Chase',1,2,0,0,0,0
---- =============================================
---- Change History 
---- =============================================
SR			Date			UpdatedBy			Desc

---- =============================================
---- Debug 
DECLARE
*/
@JobCollectionID    INT = 0
AS
BEGIN
BEGIN TRY
	SELECT Jobtitle, JobDescription, ZipCode
                             FROM JobCollection JC WITH (NOLOCK) WHERE JOBCollectionID = @JobCollectionID;
END TRY
BEGIN CATCH 
     EXEC uspErrorHandling;	
END CATCH
END

GO

