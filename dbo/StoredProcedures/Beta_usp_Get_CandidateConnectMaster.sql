CREATE PROCEDURE [dbo].[Beta_usp_Get_CandidateConnectMaster]   
-- =============================================   
 -- Author  : Final Patel   
 -- Create date : 2025-09-10   
 -- Description : Get records from dbo.CandidateConnectMaster for CandidateGroup dropdown   
 -- Parameters : Exec [dbo].[Beta_usp_Get_CandidateConnectMaster] @IsActive=1   
-- =============================================   
 @CompanyID int = 1,   
 @IsActive bit = 1   
AS   
BEGIN   
 BEGIN TRY   
  SET NOCOUNT ON;   
   
  SELECT DISTINCT   
            CandidateGroupName,   
            CandidateGroup   
  FROM dbo.CandidateConnectMaster WITH(NOLOCK)   
  WHERE CompanyID = @CompanyID   
   AND IsActive = @IsActive;   
   
 END TRY   
 BEGIN CATCH   
  EXEC dbo.uspErrorHandling   
 END CATCH;   
END

GO

