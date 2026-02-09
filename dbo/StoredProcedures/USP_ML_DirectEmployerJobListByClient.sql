CREATE PROCEDURE [USP_ML_DirectEmployerJobListByClient]
-- =============================================
-- Author:		Sandip Patel.
-- Create date: 17-12-2021
-- Description: Client JobCollection detail 
-- Parameters	:	 EXEC [dbo].[USP_ML_DirectEmployerJobListByClient] 270
/* Change History
SrNo		Updated On			Updated by			DESC
1			18-Oct-2024			Sandip & Deepali	 Commented the Expiry date condition.
*/
-- =============================================
@Company INT = 0
AS
BEGIN
	 SET NOCOUNT ON;
         BEGIN TRY
		  DECLARE @CompanyName Varchar(150) = ''
		  SELECT  @CompanyName = Company from JobScrapingCompany JSC WITH (NOLOCK)  
			Where JSC.JobScrapingCompanyID = @Company 

			SELECT ROW_NUMBER() OVER(ORDER BY JC.JobCollectionID) Srn,
										JC.JobCollectionID,JobTitle,Location, ZipCode, JobDescription
									FROM JobCollection JC WITH (NOLOCK)
									  Where --GETDATE() <= ExpirationDate AND
									    @CompanyName  = Client
									  AND  NOT EXISTS(Select 1 from ResumeMatch WITH(NOLOCK) WHERE RequirementID  = JC.JobCollectionID and requirementSourceID = 3)
									  Order by CreatedDate desc

	END TRY
	BEGIN CATCH
		EXEC uspErrorHandling;
	END CATCH
END

GO

