CREATE PROCEDURE [Beta_usp_GetAll_Notification_ReadEMail]  
-- =============================================  
-- Author  : Shailesh Desai  
-- Create date : 18-09-2018  
-- Description : Get all notification to userwise   
-- Parameters : Exec [Beta_usp_GetAll_Notification_ReadEMail]  1,1,20,2420,2,NULL,'2023-01-10','2024-01-10'  
-- =============================================  
----------------------------------------------------------------------------------------------------  
--Update History :-  
----------------------------------------------------------------------------------------------------  
--SrNo.                        UpdatedDate                    UpdatedBy                     Description  
--1.         09 Jan 2024       Kruti Tur      Added Condition : NotificationID in (1) and 1 = 1 | cab - 10137  
--2                            17-Jan-2024       Kruti tur                     Kept back : ' AND CN.UserID = @UserID ' condition   
--DECLARE    
 @CompanyID TINYINT = 1,  
 @PageNo INT = 1,  
 @PageSize INT = 10,  
 @UserID INT = 0,  
 @flag INT = 0,  
 @NotifyType VARCHAr(100)=NULL,  
 @FromDate VARCHAr(255)=NULL,  
 @ToDate VARCHAr(255)=NULL  
    
AS  
BEGIN  
 BEGIN TRY    
  
 DECLARE @FirstRec INT   
 SELECT @FirstRec = (@PageNo - 1) * @PageSize  
  
  IF(@FromDate IS NULL  
                OR @FromDate = '')  
                 BEGIN  
                     SET @FromDate = CAST('1753-1-1' AS DATETIME);  
                 END;  
             IF(@ToDate IS NULL  
                OR @ToDate = '')  
                 BEGIN  
                     SET @ToDate = GETDATE();  
                 END;  
       
  
 IF OBJECT_ID('tempdb..#TempNotifyType') IS NOT NULL  
 BEGIN  
  DROP TABLE #TempNotifyType   
 END  
 Create TABLE #TempNotifyType (ID int)  
 IF @NotifyType is null or @NotifyType=''  
  BEGIN  
   INSERT INTO #TempNotifyType  
   select NotificationID FROM NotificationNameMaster WITH(NOLOCK)  
  END  
 ELSE  
  BEGIN  
   INSERT INTO #TempNotifyType  
   SELECT Data FROM dbo.Split(@NotifyType,',')  
  END  
  
 declare @SiteUrl varchar(255)=''  
 select @SiteUrl=KeyValue from AppConfig where CompanyID=14 AND KeyText='TalentArbor.SiteURL'  
 Select MsgBody = REPLACE(  
    REPLACE(  
        REPLACE(  
        REPLACE(  
        REPLACE(  
        REPLACE(NS.MessageBody,'#CandidateName#',  '<a style="color:#0090ff ! important;" target="_blank" href='+@SiteUrl+'TalentManagement/Candidate/Details/' + Convert(varchar(50), ISNULL(CN.CandidateID,'')) + '>' +  ISNULL(CN.CandidateName,'') + '</a>')  
        ,'#ReqCode#', '<a style="color:#0090ff ! important;" target="_blank" href='+@SiteUrl+'TalentManagement/Requirement/Details/' + Convert(varchar(50),ISNULL(CN.RequirementID,'')) + '>' +ISNULL(CN.RequirementCode,'')+ '</a>')  
        ,'#CandidateFirstName#',Left( ISNULL(CN.CandidateName,''), charindex(' ',  ISNULL(CN.CandidateName,'')) ))   
        ,'#ReqID#',  ISNULL(CN.RequirementId,''))  
         ,'#CandidateID#', ISNULL(CN.CandidateID,''))  
        ,'#Username#', ISNULL(UM.DisplayUserName,''))  
        + CASE WHEN CN.NotificationOpenUrl IS NOT NULL then '. Please <a style="color:#0090ff ! important;" target="_blank" href="'+ CN.NotificationOpenUrl +'">Click here</a> to review' else '' END  
     + ' - <small>' +  isnull(FORMAT(cn.NotificationRequestDateTime , 'MM/dd/yyyy HH:mm:ss'),'') +'</small>'  
   ,NNM.NotificationName  
   ,CN.CloudNotificationID  
   ,cn.IsRead  
   , COUNT(1) OVER() AS TotalCount  
 FROM CloudNotification CN WITH(NOLOCK)  
    --INNER JOIN UserTokenTxn UT WITH (NOLOCK) ON UT.UserID = CN.UserID     
                INNER JOIN UserMaster UM WITH (NOLOCK) ON CN.UserID = UM.UserID   
    INNER JOIN NotificationNameMaster NNM WITH (NOLOCK) ON NNM.NotificationID = CN.NotificationID  
    INNER JOIN NotificationSetting NS WITH (NOLOCK) ON NS.NotificationSettingID = NNM.NotificationSettingID  
    inner join #TempNotifyType nt on nt.ID=cn.NotificationID  
             WHERE UM.IsActive = 1 AND CN.CompanyID = @CompanyID  
    AND CAST( NotificationRequestDateTime AS DATE)   
         BETWEEN  CAST(@FromDate AS DATE)  
           AND CAST(@ToDate AS DATE)   
               -- AND NotificationRequestDateTime <= getdate()   
    --AND CAST(NotificationRequestDateTime as DATETIME) > DATEADD(HH,18,  CAST(CAST(DATEADD(dd,-1, getdate()) as date)as DATETIME))  
    --AND ((CN.NotificationID in (1) and 1 = 1)OR(CN.NotificationID not in (1) and CN.UserID = @UserID))   
    --AND 1=1 in case of Candidate Apply on Job from Career Site  
    AND CN.UserID = @UserID --in case of Others  
    AND ((@flag = 1 and IsRead = 0)  
      
    OR (@flag = 2 and 1 = 1))  
  
 ORDER BY CN.CloudNotificationID DESC  
 OFFSET @FirstRec ROWS  FETCH  NEXT @PageSize Rows ONLY OPTION(RECOMPILE);  
  
 END TRY  
  
 BEGIN CATCH  
  EXEC dbo.Usperrorhandling  
 END CATCH;  
END

GO

