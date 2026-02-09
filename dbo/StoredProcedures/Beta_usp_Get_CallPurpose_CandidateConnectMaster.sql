CREATE PROCEDURE [dbo].[Beta_usp_Get_CallPurpose_CandidateConnectMaster]   
-- =============================================   
 -- Author  : Final Patel   
 -- Create date : 2025-09-10  
 -- Description : Get records from dbo.CandidateConnectMaster for CallPurpose dropdown   
 -- Parameters : Exec [dbo].[Beta_usp_Get_CallPurpose_CandidateConnectMaster] @CompanyID=1, @CandidateGroup='1', @IsActive=1   
-- =============================================   
 @CompanyID int = 1,   
 @CandidateGroup varchar(50) = NULL,   
 @IsActive bit = 1   
AS   
BEGIN   
 BEGIN TRY   
  SET NOCOUNT ON;   
   
  SELECT   
   CombinationID,   
   CandidateGroup,   
   CandidateGroupName,   
   CallPurpose,   
   CallPurposeName   
  FROM dbo.CandidateConnectMaster WITH(NOLOCK)   
  WHERE CompanyID = @CompanyID   
   AND IsActive = @IsActive   
   AND (@CandidateGroup IS NULL OR CandidateGroup = @CandidateGroup);   
   
 END TRY   
 BEGIN CATCH   
  EXEC dbo.uspErrorHandling   
 END CATCH;   
END

GO

