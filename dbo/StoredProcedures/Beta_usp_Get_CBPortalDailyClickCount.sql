CREATE PROCEDURE [Beta_usp_Get_CBPortalDailyClickCount]  
 -- =============================================  
 -- Author: Drashti Patel  
 -- Create date : June 12th 2024  
 -- Description :  click counts from table CareerBuilderAPIClickTxn, to verify the glitch of the counts  
 /*Parameters : Exec [Beta_usp_Get_CBPortalDailyClickCount] 1,10,1  
*/  
 -- =============================================  
 /*@PortalID INT = 0,  
 @RoleID INT=0*/  
 @CompanyID TINYINT=0  
AS  
BEGIN  
 BEGIN TRY  
  SET NOCOUNT ON;  
    
  DECLARE @ClicksCounts INT = 0;  
  DECLARE @DuplicateCounts INT = 0;  
  DECLARE @LimitOverCounts INT = 0;  
  DECLARE @CountsPerCBRules INT =0;  
  DECLARE @CandidateCounts INT = 0;  
  SELECT   
   @ClicksCounts = (SELECT COUNT(1) FROM CareerBuilderAPIClickTxn WITH (NOLOCK)  
        WHERE DATEADD(dd, 0, DATEDIFF(dd, 0, RequestDate))=DATEADD(dd, 0, DATEDIFF(dd, 0, GETDATE()))  
        AND IsClickUsed = 1),  
   @DuplicateCounts = (SELECT COUNT(1) FROM CareerBuilderAPIClickTxn WITH (NOLOCK)  
        WHERE DATEADD(dd, 0, DATEDIFF(dd, 0, RequestDate))=DATEADD(dd, 0, DATEDIFF(dd, 0, GETDATE()))  
        AND IsDuplicateClick = 1),  
   @LimitOverCounts = (SELECT COUNT(1) FROM CareerBuilderAPIClickTxn WITH (NOLOCK)  
        WHERE DATEADD(dd, 0, DATEDIFF(dd, 0, RequestDate))=DATEADD(dd, 0, DATEDIFF(dd, 0, GETDATE()))  
        AND IsLimitOver = 1),  
   @CandidateCounts = (SELECT count(DISTINCT CP.PortalID) FROM CandidatePortal cp WITH (NOLOCK)  
        INNER JOIN  CandidateMaster cm WITH (NOLOCK) ON cm.CandidateID=cp.CandidateID  
        INNER JOIN UserMaster UM WITH(NOLOCK) ON UM.UserID=CP.CreatedBy  
        INNER JOIN CareerBuilderAPIClickTxn CBACT WITH (NOLOCK) ON CBACT.ResumeID = cp.PortalResumeID  
        WHERE DATEADD(dd, 0, DATEDIFF(dd, 0, CP.CreatedDate))=DATEADD(dd, 0, DATEDIFF(dd, 0, GETDATE()))  
         AND CM.CompanyID=@CompanyID AND   
         DATEADD(dd, 0, DATEDIFF(dd, 0, CM.CreatedDate))=DATEADD(dd, 0, DATEDIFF(dd, 0, GETDATE())));  
  
  SELECT @CountsPerCBRules = @ClicksCounts - (@DuplicateCounts + @LimitOverCounts);  
  
  SELECT @ClicksCounts AS ClicksCounts, @DuplicateCounts AS DuplicateCounts, @LimitOverCounts AS LimitOverCounts, @CandidateCounts AS CandidateCounts, @CountsPerCBRules AS CountsPerCBRules;  
  
    
 END TRY  
  
 BEGIN CATCH  
  EXEC dbo.Usperrorhandling  
 END CATCH;  
END

GO

