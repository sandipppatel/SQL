create PROCEDURE [dbo].[Beta_usp_Report_User_Performance_ControlPanel]        
----Author : Sandip Patel       
----Created On: 11-03-2025        
----Decription: Summary Report of TR Performance detials.         
----Parameters: Exec [Beta_usp_Report_User_Performance_ControlPanel]  @StartDate = '2025-08-19',@EndDate = '2025-08-19', @CompanyID =  1      
--DECLARE      
@StartDate DATETIME =  null---'2025-06-12' ---'2017-06-05'        
,@EndDate DATETIME =   null--- '2025-06-12' --- '2017-06-10'      
,@CompanyID TINYINT = 1      
AS        
BEGIN          
 BEGIN TRY        
  SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;        
  SET NOCOUNT ON;        
          
       
      
      DECLARE @Inhouse INT =0, @Active BIT = 1        
       ,@LogInUserID INT=55         
      DECLARE @InHouseClientID INT=110, @Day int = 0      
        
    IF (datename(weekday,GETDATE()) = 'Monday')
    BEGIN
        SET @Day = 3;
    END
    ELSE
    BEGIN
        SET @Day = 1;
    END
      
    SET @StartDate = GETDATE() - @Day       
   
    SET @EndDate = GETDATE() - @Day      
  
         
      IF object_id('tempdb..#UserListWithGoal') IS NOT NULL        
          BEGIN        
            DROP TABLE #UserListWithGoal        
          END       
        
                  
      
 SELECT um.UserID          
    ,um.DisplayUserName, UserEmail as Email           
    ,uct.CompanyID        
    INTO #UserListWithGoal      
  FROM UserMaster UM WITH (NOLOCK)         
         
      LEFT JOIN ( SELECT MIN(UserActiveFromDate) UserActiveFromDate, UAF.UserID                
      FROM UserActiveFrom UAF WITH (NOLOCK)                
      GROUP BY UAF.UserID                
    ) UserActiveFrom ON UserActiveFrom.UserID = UM.UserID                
      LEFT JOIN RoleMAster userRoles WITH(NOLOCK) ON userRoles.RoleID=UM.RoleID                        
      INNER JOIN LocationMaster LM WITH(NOLOCK) ON LM.LocationID = UM.LocationID          
      INNER JOIN (      
       SELECT userID, uct.CompanyID FROM UserCompanyTxn uct WITH(NOLOCK)          
         WHERE CompanyID=@CompanyID          
        GROUP BY userID,CompanyID      
      ) uct ON uct.UserID=um.UserID          
   WHERE ((@Active = 1 AND UM.IsActive = 1) OR (@Active = 0 AND 1 = 1))          
   AND UM.RoleID IN (8,35,36,13,14,28,12)      
   And UM.UserID  not in (30, 94)    
     
    Select   UserID,  DisplayUserName, UserEmail Email ,CompanyID ,   
         121 as SubmissionCount, 14 as InterviewCount, 2 OfferCount, 1 as HiredCount, 50 as  EmailsCount, 13 as  CallsCount,  
         11 as VoiceCallsCount  
    FROM UserMaster WITH(NOLOCK) WHERE   UserID in (1339,2213)  
  
   UNION ALL   
     
   SELECT  USR.UserID,  USR.DisplayUserName, USR.Email ,USR.CompanyID,  
    SubmissionCount = (SELECT Count(1)     
     FROM dbo.VW_Submission MS      
     WHERE MS.CompanyID=@CompanyID         
      AND Ms.ActionID >= 3        
      AND CAST(MS.ActionTakenDate  as date) BETWEEN CAST(@StartDate as date) AND CAST(@EndDate as date)     
      AND MS.SubmissionStatus = 2    
      AND  MS.ActionTakenByUserID = USR.UserID ),    
       
   InterviewCount = (SELECT Count(1)    
     FROM VW_Interview MS WITH (NOLOCK)        
     WHERE CAST(MS.ActionTakenDate as Date) BETWEEN CAST(@StartDate as date) AND CAST(@EndDate as date)        
      and ms.CompanyID = @CompanyID AND MS.SubmissionByUserID = USR.UserID   ),    
    
   OfferCount = (SELECT Count(1)    
     FROM VW_OfferReceived MS WITH (NOLOCK)        
     WHERE CAST(MS.ActionTakenDate as Date) BETWEEN CAST(@StartDate as date) AND CAST(@EndDate as date)        
      and ms.CompanyID = @CompanyID AND MS.SubmissionByUserID = USR.UserID   ),  

  HiredCount = (SELECT  Count(1)    
     FROM VW_Hired MS WITH (NOLOCK)        
     WHERE CAST(MS.ActionTakenDate as date) BETWEEN CAST(@StartDate as date) AND CAST(@EndDate as date)        
      AND MS.ActionTaken = 7        
      AND MS.HiringStatusID = 2      
      AND MS.CompanyID = @CompanyID      
      AND MS.SubmissionByUserID = USR.UserID   ),    
    
  EmailsCount = (SELECT COUNT(etc.EmailToCandidateID)    
                 FROM  EmailToCandidate etc WITH (NOLOCK)     
         INNER JOIN EmailToCandidateTxn ECT WITH(NOLOCK)     
          ON ETC.EmailToCandidateID = ECT.EmailToCandidateID    
                  WHERE etc.UserID = USR.UserID      
          AND CAST(etc.EmailSentDate as date) BETWEEN CAST(@StartDate as date) AND CAST(@EndDate as date)        
    ),    
  CallsCount = ( SELECT Count(1)     
                 FROM CallConversation CC WITH (NOLOCK)       
     INNER JOIN CandidateCallConversationTxn CCCT WITH (NOLOCK) ON CCCT.CallConversationID = CC.CallConversationID            
     INNER JOIN UserMaster UM WITH(NOLOCK) ON CCCT.UserID = UM.UserID      
     LEFT JOIN RequirementMaster RM WITH(NOLOCK) ON rm.RequirementID=CCCT.RequirementID       
     LEFT JOIN CandidateMaster CM WITH(NOLOCK)ON CM.CandidateID=CCCT.CandidateID       
     WHERE   CC.CompanyID = @CompanyID            
      AND CAST(CandidateCallConversationDate as date) BETWEEN  CAST(@StartDate as date) AND CAST(@EndDate as date)       
      AND  TemplateID NOT IN(12,19) --Otrher then Voice Message             
      AND CCCT.CandidateID NOT IN (SELECT CandidateID FROM CandidatePortal WITH (NOLOCK) WHERE PortalNameID = 18 )       
      AND USR.UserID = UM.UserID      
      ),    
  VoiceCallsCount =( SELECT Count(1)     
                 FROM CallConversation CC WITH (NOLOCK)       
     INNER JOIN CandidateCallConversationTxn CCCT WITH (NOLOCK) ON CCCT.CallConversationID = CC.CallConversationID            
     INNER JOIN UserMaster UM WITH(NOLOCK) ON CCCT.UserID = UM.UserID      
     LEFT JOIN RequirementMaster RM WITH(NOLOCK) ON rm.RequirementID=CCCT.RequirementID       
     LEFT JOIN CandidateMaster CM WITH(NOLOCK)ON CM.CandidateID=CCCT.CandidateID       
     WHERE   CC.CompanyID = @CompanyID            
      AND CAST(CandidateCallConversationDate as date) BETWEEN  CAST(@StartDate as date) AND CAST(@EndDate as date)       
      AND  TemplateID IN (12,19) --Otrher then Voice Message             
      AND CCCT.CandidateID NOT IN (SELECT CandidateID FROM CandidatePortal WITH (NOLOCK) WHERE PortalNameID = 18 )       
      AND USR.UserID = UM.UserID      
      )    
      FROM  #UserListWithGoal USR WITH(nolock)     
           
       
      
      
       
         
          
  SET NOCOUNT OFF        
 END TRY        
        
 BEGIN CATCH        
  EXEC uspErrorHandling        
 END CATCH;        
END

GO

