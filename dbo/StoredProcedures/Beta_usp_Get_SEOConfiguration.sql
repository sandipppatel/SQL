CREATE PROCEDURE [Beta_usp_Get_SEOConfiguration]
-- =============================================
-- Author		: KRUTI TUR
-- Create date	: 21/4/2023
-- Description	: Get Marketing role wise SEO configuration
-- Parameters	: Exec [Beta_usp_Get_SEOConfiguration] 1,1,1
-- =============================================
@UserID INT=0,
@RequirementID INT=0,
@CompanyID TINYINT = 0
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
             SELECT COUNT(1)
             FROM SEOConfigurationMaster WITH (NOLOCK) WHERE RequirementID = @RequirementID
         END TRY
         BEGIN CATCH
             EXEC dbo.Usperrorhandling;
         END CATCH;
     END;

GO

