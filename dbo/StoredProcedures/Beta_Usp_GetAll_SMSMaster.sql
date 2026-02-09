CREATE PROCEDURE [dbo].[Beta_Usp_GetAll_SMSMaster]      
      
/*      
--------------------------------------------------------------      
Author  : Sweta Rana      
Created On : 31/08/2017      
Description : Get SMS CandidateWise      
Parameters : EXEC  [dbo].[Beta_Usp_GetAll_SMSMaster]      
    @PageNo  = 1      
    ,@PageSize  = 100      
    ,@ClientID=0      
    ,@RequirementID=0      
    ,@CandidateID=0      
    ,@StartDate  = null     
    ,@EndDate  = null    
    ,@ActionID =0      
    ,@TypeID=0      
    ,@CompanyID=14    
 ,@userID=1341    
------------------------------------------------------------------         
--update by : Haresh Kyada      
--Date : 20 SEPT 2024      
--Desc: added sms unsubscribe flag in select list      
------------------------------------------------------------------         
--update by : Vishakha Thorave     
--Date : 19 August 2025     
--Desc: added SmsId in select list    
--Update By : Haresh Kyada  
--Date : 05 SEPT 2025  
--DESC : RangamWorks Group policy apply for role   
*/      
      
@PageNo INT = 1      
 ,@PageSize INT = 0      
 ,@ClientID INT = 0      
 ,@RequirementID INT = 0      
 ,@CandidateID INT = 0      
 ,@StartDate DATETIME = NULL --N'2017-05-15'      
 ,@EndDate DATETIME = NULL  --N'2017-05-31'      
 ,@ActionID INT = 0      
 ,@TypeID INT = 0      
 ,@CompanyID TINYINT=0      
 ,@UserID INT=0      
AS      
     BEGIN      
         BEGIN TRY      
             ---SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED      
            SET NOCOUNT ON;      
   DECLARE @Inhouse INT =0      
   DECLARE @InHouseClientID INT=110      
   DECLARE @PermissionID INT;    
   SELECT @PermissionID = PermissionID    
 FROM UserPermission WITH (NOLOCK)    
 WHERE UserID = @UserID    
   AND PermissionID = (    
   SELECT KeyValue    
   FROM AppConfig WITH (NOLOCK)    
   WHERE KeyText = 'RangamWorks-Groups'    
   );   
    SET @PermissionID = ISNULL(@PermissionID, 0);   
  
   SELECT @Inhouse=UM.PermissionID FROM Permission P WITH(NOLOCK)       
   inner join UserPermission UM WITH(NOLOCK)      
   ON UM.PermissionID=P.PermissionID       
   WHERE PermissionDescription='HumanResource-IsInHouseAccess' AND UM.UserID=@UserID      
      
            DECLARE @firstRecord INT;      
            IF(@PageSize = 0)      
                BEGIN      
                    SELECT @PageSize = COUNT(0)      
                    FROM ClientInteraction;      
                END;      
            SET @firstRecord = (@pageNo - 1) * @pageSize;      
         
   IF @StartDate IS NULL      
    BEGIN      
     SET @StartDate = DATEADD(dd, 0, DATEDIFF(dd, 0, GETDATE()-5000))      
    END      
      
   IF @EndDate IS NULL      
    BEGIN      
     SET @EndDate = GETDATE()      
    END;       
      
       DECLARE @TotalSend INT,  
  @TotalReceived INT;  
  
 SELECT @TotalSend=COUNT(0) FROM SMSMaster SMS2 WITH (NOLOCK)              
 WHERE  SMS2.IsSMSReceiveOrSend = 1     
  AND SMS2.CompanyID=@CompanyID     
        AND (    
        (@PermissionID = 0 AND NOT EXISTS (    
            SELECT 1     
            FROM CandidateRangamworksTxn cr WITH (NOLOCK)    
            WHERE cr.CandidateID = SMS2.CandidateID    
              AND cr.CompanyID = SMS2.CompanyID    
        ))    
        OR    
        (@PermissionID > 0 AND EXISTS (        
            SELECT 1         
            FROM CandidateRangamworksTxn cr WITH (NOLOCK)        
            WHERE cr.CandidateID = SMS2.CandidateID        
              AND cr.CompanyID = SMS2.CompanyID        
        ))    
  )             
                  
 SELECT @TotalReceived=COUNT(0) FROM SMSMaster SMS2 WITH (NOLOCK)      
 WHERE SMS2.IsSMSReceiveOrSend = 0     
  AND SMS2.CompanyID=@CompanyID     
  AND (    
        (@PermissionID = 0 AND NOT EXISTS (    
            SELECT 1     
            FROM CandidateRangamworksTxn cr WITH (NOLOCK)    
            WHERE cr.CandidateID = SMS2.CandidateID    
              AND cr.CompanyID = SMS2.CompanyID    
        ))    
        OR    
        (@PermissionID > 0 AND EXISTS (        
            SELECT 1         
            FROM CandidateRangamworksTxn cr WITH (NOLOCK)        
            WHERE cr.CandidateID = SMS2.CandidateID        
              AND cr.CompanyID = SMS2.CompanyID        
        ))    
  )             
           
       
  ;WITH A  AS (SELECT DISTINCT      
  SMSID,    
  IsSMSReceiveOrSend,    
  SMSStatus=CASE WHEN IsSMSReceiveOrSend = 1      
     THEN 'Sent'                                             
     ELSE 'Received'      
     END ,    
  SMSSent=CASE      
       WHEN SMSActualStatus = 1      
       THEN 'Success'      
       WHEN SMSActualStatus = 0      
       THEN 'Failed'      
       ELSE '--'      
      END  ,    
  cm.CandidateID,      
  ISNULL(NULLIF(CONCAT(cm.FirstName, ' ', NULLIF(CONCAT(cm.LastName, ' '), ' ')), ''), cm.Email) AS CandidateName,      
        SMS.SMSDateTime      
  ,SMS.SMSBody    
        ,SMS.RequirementID    
  ,RM.RequirementCode    
        ,CMM.ClientID      
        ,SMS.ActionID      
        ,SS.SelectionID       
        ,SMS.CompanyID            
        FROM SMSMaster SMS WITH (NOLOCK)      
   INNER JOIN CandidateMaster cm WITH (NOLOCK) ON cm.CandidateID = SMS.CandidateID      
   LEFT JOIN RequirementMaster RM With(NOLOCK) ON SMS.RequirementID = RM.RequirementID      
   LEFT JOIN ClientMaster CMM With(NOLOCK) ON CMM.ClientID = RM.ClientID      
   LEFT JOIN Selection SS With(NOLOCK) ON SS.CandidateID = SMS.CandidateID AND SS.RequirementID = SMS.RequirementID      
        WHERE SMS.CompanyID=@CompanyID     
   AND ((@Inhouse>0 AND 1=1)      
    OR( @Inhouse=0 AND       
    (RM.ClientID<>@InHouseClientID      
    OR ISNULL(RM.RequirementID,0)=0      
    OR (RM.RequirementID IN (      
      (select RequirementID FROM RequirementAssignTxn a Where a.RequirementID = RM.RequirementID and  a.UserID = @UserID AND a.IsRequirementAssignedActive=1)      
     union select RequirementID FROM RequirementUserTxn a Where a.RequirementID = RM.RequirementID and  a.TeamLead= @UserID      
     union select RequirementID FROM RequirementUserTxn a Where a.RequirementID = RM.RequirementID and  a.AccountManager= @UserID)      
      ))))      
   AND (((@ClientId <> 0 AND RM.ClientID = @ClientId) OR (@ClientId = 0 AND 1 = 1))      
   AND ((@RequirementID <> 0 AND SMS.RequirementID = @RequirementID) OR (@RequirementID = 0 AND 1 = 1))       
   AND ((@CandidateID <> 0 AND SMS.CandidateID = @CandidateID) OR (@CandidateID = 0 AND 1 = 1)))       
   AND  CAST(SMS.SMSDateTime AS DATE)  BETWEEN  CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE)       
   AND ((@ActionID <> 0 AND SMS.ActionID = @ActionID) OR (@ActionID = 0 AND 1 = 1))      
   AND ((@TypeID = 1 AND SMS.IsSMSReceiveOrSend = @TypeID)     
   OR (@TypeID = 2 AND SMS.IsSMSReceiveOrSend = 0)     
   OR (@TypeID = 0 AND 1 = 1))      
   AND (    
        (@PermissionID = 0 AND NOT EXISTS (    
            SELECT 1     
            FROM CandidateRangamworksTxn cr WITH (NOLOCK)    
            WHERE cr.CandidateID = SMS.CandidateID    
              AND cr.CompanyID = SMS.CompanyID    
        ))    
        OR    
        (@PermissionID > 0 AND EXISTS (        
            SELECT 1         
            FROM CandidateRangamworksTxn cr WITH (NOLOCK)        
            WHERE cr.CandidateID = SMS.CandidateID        
              AND cr.CompanyID = SMS.CompanyID        
        ))    
  )             
         )  
     
     ,B AS (      
   SELECT ROW_NUMBER() OVER(PARTITION BY CandidateID ORDER BY SMSDateTime DESC) RN,* FROM A)      
     ,C AS (      
  SELECT  
    SMSID,  
   IsSMSReceiveOrSend,      
   CandidateID,      
   CandidateName,      
   ClientID,      
   ActionID,      
   SelectionID,      
   COUNT(1) OVER() AS TotalCount,      
   B.SMSBody,      
   B.SMSStatus,      
   B.SMSSent,    
   B.RequirementCode,      
   B.RequirementID,      
   SMSDate =CAST(B.SMSDateTime AS DATETIME)      
  ,TotalSend =@TotalSend  
  ,TotalReceive=@TotalReceived  
      FROM B      
      WHERE     
   B.RN = 1    
       )      
     SELECT   
    SMSID,  
    IsSMSReceiveOrSend ,      
        C.CandidateID,      
        CandidateName ,      
        ClientID ,      
        ActionID ,      
        SelectionID ,      
        TotalCount ,      
        SMSBody ,      
        SMSStatus ,      
        SMSSent ,      
        RequirementCode ,      
        RequirementID ,      
        SMSDate ,      
        TotalSend ,      
        TotalReceive,       
        cf.UnSubscribedSMS       
        FROM C      
        LEFT JOIN Beta_vw_Candidate_Flags CF WITH (NOLOCK)       
        ON CF.CandidateID = C.CandidateID      
                  ORDER BY       
       C.SMSDate DESC                                  
                  OFFSET @firstRecord ROWS FETCH NEXT @pageSize ROWS ONLY;      
             SET NOCOUNT OFF;      
         END TRY      
         BEGIN CATCH      
             EXEC uspErrorHandling;      
         END CATCH;      
     END;

GO

