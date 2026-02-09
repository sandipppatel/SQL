CREATE PROCEDURE [Beta_usp_Get_PortalDailyLimit]  
 -- =============================================  
 -- Author: HARESH KYADA  
 -- Create date : 22-Jan-16  
 -- Description :  PortalDailyLimit for individual   
 /*Parameters : Exec [Beta_Usp_Get_PortalDailyLimit] 1,10,1  
*/  
 -- =============================================  
 @PortalID INT = 0,  
 @RoleID INT=0  
 ,@CompanyID TINYINT=0  
AS  
BEGIN  
 BEGIN TRY  
  SET NOCOUNT ON;  
    
  DECLARE @DailyViewCount INT  
  
  DECLARE @DailyLimit INT=150  
   IF(@PortalID=1)--MONSTER LIMIT  
    BEGIN  
    IF @RoleID IN(10,31,32)  
      BEGIN  
       SELECT @DailyLimit = CONVERT(INT, KeyValue)  from AppConfig WITH(NOLOCK) where KeyText='Monster.SAPortalLimit' and CompanyID = @CompanyID  
         
       SELECT @DailyViewCount=COUNT(0) FROM CandidatePortal cp WITH (NOLOCK)  
        INNER JOIN  CandidateMaster cm WITH (NOLOCK)   
         ON cm.CandidateID=cp.CandidateID  
        INNER JOIN UserMaster UM WITH(NOLOCK)  
         ON UM.UserID=CP.CreatedBy  
        WHERE DATEADD(dd, 0, DATEDIFF(dd, 0, CP.CreatedDate))=DATEADD(dd, 0, DATEDIFF(dd, 0, GETDATE()))  
         AND CP.PortalNameID=@PortalID  
         AND PortalResumeID IS NOT NULL AND PortalResumeID <> ''   
         AND CM.CompanyID=@CompanyID AND UM.RoleID IN(10,31,32)  
      END  
     ELSE  
         BEGIN  
        SELECT @DailyLimit = KeyValue  from AppConfig WITH(NOLOCK) where KeyText='Monster.PortalLimit' and CompanyID = @CompanyID  
  
        SELECT @DailyViewCount=COUNT(0) FROM CandidatePortal cp WITH (NOLOCK)  
        INNER JOIN  CandidateMaster cm WITH (NOLOCK)   
         ON cm.CandidateID=cp.CandidateID  
        INNER JOIN UserMaster UM WITH(NOLOCK)  
         ON UM.UserID=CP.CreatedBy  
        WHERE DATEADD(dd, 0, DATEDIFF(dd, 0, CP.CreatedDate))=DATEADD(dd, 0, DATEDIFF(dd, 0, GETDATE()))  
         AND CP.PortalNameID=@PortalID  
         AND PortalResumeID IS NOT NULL AND PortalResumeID <> ''   
         AND CM.CompanyID=@CompanyID AND UM.RoleID NOT IN(10,31,32)  
         END  
    END  
   ELSE IF(@PortalID=2)--CAREER BUILDER LIMIT  
    BEGIN      
     ----SA Role Only career builder view (daily limit 50)  
     IF @RoleID IN(10,31,32)  
      BEGIN  
       SELECT @DailyLimit = KeyValue  from AppConfig WITH(NOLOCK) where KeyText='CareerBuilder.SAPortalLimit' and CompanyID = @CompanyID  
         
       /*SELECT @DailyViewCount=COUNT(0) FROM CandidatePortal cp WITH (NOLOCK)  
        INNER JOIN  CandidateMaster cm WITH (NOLOCK)   
         ON cm.CandidateID=cp.CandidateID  
        INNER JOIN UserMaster UM WITH(NOLOCK)  
         ON UM.UserID=CP.CreatedBy  
        WHERE DATEADD(dd, 0, DATEDIFF(dd, 0, CP.CreatedDate))=DATEADD(dd, 0, DATEDIFF(dd, 0, GETDATE()))  
         AND CP.PortalNameID=@PortalID  
         AND PortalResumeID IS NOT NULL AND PortalResumeID <> ''   
         AND CM.CompanyID=@CompanyID AND UM.RoleID in(10,31,32)*/  
       /*Removed join with CandidateMaster to get correct count of clicks - Darshti*/  
       SELECT @DailyViewCount=COUNT(0) FROM CareerBuilderAPICallTXN API WITH (NOLOCK)  
        LEFT JOIN UserMaster UM WITH(NOLOCK) ON UM.UserID=API.UserID  
        WHERE IsClickUsed = 1   
         AND DATEADD(dd, 0, DATEDIFF(dd, 0, RequestDate))=DATEADD(dd, 0, DATEDIFF(dd, 0, GETDATE()))  
         AND UM.RoleID in(10,31,32)  
      END  
     ELSE  
      BEGIN  
       SELECT @DailyLimit = KeyValue  from AppConfig WITH(NOLOCK) where KeyText='CareerBuilder.PortalLimit' and CompanyID = @CompanyID         
         
       /*SELECT @DailyViewCount=COUNT(0) FROM CandidatePortal cp WITH (NOLOCK)  
        INNER JOIN  CandidateMaster cm WITH (NOLOCK)   
         ON cm.CandidateID=cp.CandidateID  
        INNER JOIN UserMaster UM WITH(NOLOCK)  
         ON UM.UserID=CP.CreatedBy  
        WHERE DATEADD(dd, 0, DATEDIFF(dd, 0, CP.CreatedDate))=DATEADD(dd, 0, DATEDIFF(dd, 0, GETDATE()))  
         AND CP.PortalNameID=@PortalID  
         AND PortalResumeID IS NOT NULL AND PortalResumeID <> ''   
         AND CM.CompanyID=@CompanyID AND UM.RoleID NOT IN(10,31,32)*/  
       /*Removed join with CandidateMaster to get correct count of clicks - Darshti*/  
       SELECT @DailyViewCount=COUNT(0) FROM CareerBuilderAPICallTXN API WITH (NOLOCK)  
        LEFT JOIN UserMaster UM WITH(NOLOCK) ON UM.UserID=API.UserID  
        WHERE IsClickUsed = 1   
         AND DATEADD(dd, 0, DATEDIFF(dd, 0, RequestDate))=DATEADD(dd, 0, DATEDIFF(dd, 0, GETDATE()))  
         AND UM.RoleID NOT IN(10,31,32)  
      END  
       
    END   
   ELSE IF(@PortalID=3) -- DICE LIMIT  
    BEGIN  
     SET @DailyLimit=150  
    END  
  
    
  
  --SELECT @DailyViewCount= count(0) from CandidatePortal cp WITH (NOLOCK)  
  -- INNER JOIN  CandidateMaster cm WITH (NOLOCK)   
  --  ON cm.CandidateID=cp.CandidateID  
  --WHERE DATEADD(dd, 0, DATEDIFF(dd, 0, CP.CreatedDate))=DATEADD(dd, 0, DATEDIFF(dd, 0, GETDATE()))  
  -- AND CP.PortalNameID=@PortalID     
  -- AND PortalResumeID is not null and PortalResumeID <> '' -- Added by Nehal/Haresh  
  -- AND CM.CompanyID=@CompanyID  
     
  IF(EXISTS(SELECT  1 FROM PortalDailyLimit WITH (NOLOCK)  
   WHERE PortalID = @PortalID AND CompanyID=@CompanyID  
    AND DATEDIFF(DAY,DailyViewDate,GETDATE())=0))  
   BEGIN  
    SELECT DailyLimit=@DailyLimit  
     ,@DailyViewCount AS DailyView  
     ,PortalID   
     ,LimitExceed=CASE WHEN (@DailyLimit-@DailyViewCount)<=0 THEN 1 ELSE 0 END  
    FROM PortalDailyLimit WITH (NOLOCK)  
     WHERE PortalID = @PortalID  
      AND DATEDIFF(DAY,DailyViewDate,GETDATE())=0   
      AND CompanyID=@CompanyID       
   END  
  ELSE  
   BEGIN  
    SELECT  DailyLimit=@DailyLimit    
    ,@DailyViewCount AS DailyView  
    ,PortalID =@PortalID      
    ,LimitExceed=CASE WHEN (@DailyLimit-@DailyViewCount)<=0 THEN 1 ELSE 0 END  
   END  
    
 END TRY  
  
 BEGIN CATCH  
  EXEC dbo.Usperrorhandling  
 END CATCH;  
END

GO

