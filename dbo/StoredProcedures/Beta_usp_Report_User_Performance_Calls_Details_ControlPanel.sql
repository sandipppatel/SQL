
CREATE PROCEDURE [dbo].[Beta_usp_Report_User_Performance_Calls_Details_ControlPanel]  
----Author : Sunil Jadhav  
----Created On: 11-03-2025  
----Decription: Summary Report of TR Performance Calls And Emails detials.   
----Parameters: Exec [dbo].[Beta_usp_Report_User_Performance_Calls_Details_ControlPanel] @CompanyID  = 1    
@CompanyID TINYINT         = 1   
AS  
BEGIN    
 BEGIN TRY  
  SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;  
  SET NOCOUNT ON;  
  DECLARE      
  @Active    BIT             = 1,        
  @StartDate DATETIME        = NULL ,--'2025-01-01', -- '2023-03-07',        
  @EndDate   DATETIME        = NULL ,--'2025-01-31', -- '2023-03-07',        
  --@UserIDs   varchar(500)    = NULL,--'2030', --'432,1441',         
  @LogInUserID INT           = 55    
--,@CompanyID TINYINT         = 1   
      
            
   DECLARE @Inhouse INT =0        
   DECLARE @InHouseClientID INT=110        
          
   SELECT @Inhouse=UM.PermissionID FROM Permission P WITH(NOLOCK)         
    inner join UserPermission UM WITH(NOLOCK)        
     ON UM.PermissionID=P.PermissionID         
   WHERE PermissionDescription='HumanResource-IsInHouseAccess' AND UM.UserID=@LogInUserID        
         
   IF @StartDate IS NULL        
                 BEGIN        
                     SET @StartDate = DATEADD(dd, 0, DATEDIFF(dd, 365, GETDATE()));        
                 END;        
              
             IF @EndDate IS NULL        
                 BEGIN        
                     SET @EndDate = GETDATE();        
                 END        
                  
            SET @StartDate = dateadd(d, datediff(d, 0, @StartDate), 0)           
           
            SET @EndDate=DATEADD(ms, 86399997,convert(varchar(12), @EndDate ,101))        
        
   ;WITH USERLIST AS(  
   SELECT DISTINCT um.UserID    
   ,uct.CompanyID  
   FROM UserMaster UM WITH (NOLOCK)   
   LEFT JOIN (SELECT userID,uct.CompanyID FROM UserCompanyTxn uct WITH(NOLOCK)    
      WHERE CompanyID=@CompanyID    
      GROUP BY userID,CompanyID) uct ON uct.UserID=um.UserID    
   WHERE ((@Active = 1 AND UM.IsActive = 1) OR (@Active = 0 AND 1 = 1))    
  AND UM.RoleID IN (8,35,36,13,14,28,12)  
  --AND UM.UserID = 1889
  )     
 SELECT distinct CC.CallConversationID, CC.CallSummary,CC.TemplateID ,  
     CAST (CCCT.CandidateCallConversationDate AS DATE) CandidateCallConversationDate,  
           CCCT.CandidateID,  
        CCCT.RequirementID,  
        RM.RequirementCode,  
        CandidateName=isnull(CM.FirstName, '')+' '+isnull(CM.LastName, '') ,  
                        CCCT.UserID         
                 FROM CallConversation CC WITH (NOLOCK)   
                   INNER JOIN CandidateCallConversationTxn CCCT WITH (NOLOCK) ON CCCT.CallConversationID = CC.CallConversationID        
       INNER JOIN USERLIST ON CCCT.UserID = USERLIST.UserID  
                   LEFT JOIN RequirementMaster RM WITH(NOLOCK) ON rm.RequirementID=CCCT.RequirementID   
       LEFT JOIN CandidateMaster CM WITH(NOLOCK)ON CM.CandidateID=CCCT.CandidateID   
     WHERE   CC.CompanyID = @CompanyID        
      AND CandidateCallConversationDate BETWEEN @StartDate AND @EndDate        
      AND  TemplateID NOT IN(12,19) --Otrher then Voice Message         
      AND CCCT.CandidateID NOT IN (SELECT CandidateID FROM CandidatePortal WITH (NOLOCK) WHERE PortalNameID = 18 )        
       
     UNION  
  
     SELECT distinct CC.CallConversationID, CC.CallSummary,CC.TemplateID ,  
       CAST (CCCT.CandidateCallConversationDate AS DATE) CandidateCallConversationDate,  
             CCCT.CandidateID,  
             CCCT.RequirementID,  
             RM.RequirementCode,  
             CandidateName=isnull(CM.FirstName, '')+' '+isnull(CM.LastName, '') ,  
           CCCT.UserID       
          FROM CallConversation CC WITH (NOLOCK)        
            INNER JOIN CandidateCallConversationTxn CCCT WITH (NOLOCK) ON CCCT.CallConversationID = CC.CallConversationID        
          INNER JOIN USERLIST ON CCCT.UserID = USERLIST.UserID  
          LEFT JOIN RequirementMaster RM WITH(NOLOCK)   ON rm.RequirementID=CCCT.RequirementID        
          LEFT JOIN CandidateMaster CM WITH(NOLOCK)ON CM.CandidateID=CCCT.CandidateID   
        
       WHERE  CC.CompanyID = @CompanyID        
          AND CandidateCallConversationDate BETWEEN @StartDate AND @EndDate        
       AND TemplateID IN (12,19) --Voice Message         
       AND CCCT.CandidateID NOT IN        
          (        
           SELECT CandidateID        
           FROM CandidatePortal WITH (NOLOCK)        
           WHERE PortalNameID = 18        
          )        
         
      
  
  
  
     SET NOCOUNT OFF  
 END TRY  
  
 BEGIN CATCH  
  EXEC uspErrorHandling  
 END CATCH;  
END

GO

