      
      
CREATE PROCEDURE [dbo].[Beta_usp_IU_UserPerformanceGoals]      
 -- =============================================      
-- Author : Sweta Rana       
-- Create date : 30-03-2021      
 -- Description : Insert or update UserPerformanceGoals for individual       
 /*Parameters : Exec [Beta_usp_IU_UserPerformanceGoals]       
 History Changes :       
SRNo  Changed Date   Changed By    Description         
1     11/10/2025     Jaimin Patel  @ConfigEmails condition comment as per LAVA mail on 08/11/2025 subject is "KPI Goal For Ashish Makwana". 
*/      

 -- =============================================      
 @UserGoalID INT = 0      
 ,@UserID INT=0      
 ,@GoalStartDate Datetime      
 ,@GoalEndDate Datetime      
 ,@GoalDuration INT=1      
 ,@SubmissionGoal Decimal(5,2)=0.00      
 ,@InterviewGoal Decimal(5,2)=0.00      
 ,@StartGoal Decimal(5,2)=0.00      
 ,@GPGoal Decimal(5,2)=0.00      
 ,@CreatedOrModifiedBy INT=0      
 ,@CompanyID TINYINT=NULL      
AS      
BEGIN      
 BEGIN TRY      
  SET NOCOUNT ON;      
      
  DECLARE @ID INT      
      
        
  BEGIN      
   IF (      
     NOT EXISTS (      
      SELECT 1      
      FROM UserPerformanceGoals WITH (NOLOCK)    
      WHERE UserGoalID=@UserGoalID      
      AND UserID=@UserID      
      )      
     )      
    BEGIN      
     INSERT INTO [dbo].[UserPerformanceGoals]      
        ([UserID]      
        ,[GoalStartDate]      
        ,[GoalEndDate]      
        ,[GoalDuration]      
        ,[SubmissionGoal]      
        ,[InterviewGoal]      
        ,[StartGoal]      
        ,[GPGoal]      
        ,[CreatedBy]      
        ,[CreatedDate]      
        ,[CompanyID])      
     VALUES (      
      @UserID,      
      @GoalStartDate,      
      @GoalEndDate,      
      @GoalDuration,      
      @SubmissionGoal,      
      @InterviewGoal,      
      @StartGoal,      
      @GPGoal,      
      @CreatedOrModifiedBy,      
      GETDATE(),      
      @CompanyID      
        )      
      
     SET @ID = IDENT_CURRENT('UserPerformanceGoals')      
           
          
    END      
   ELSE      
    BEGIN      
     UPDATE [dbo].UserPerformanceGoals      
     SET      
     GoalStartDate=@GoalStartDate,      
     GoalEndDate=@GoalEndDate,      
     GoalDuration=@GoalDuration,      
     SubmissionGoal=@SubmissionGoal,      
     InterviewGoal=@InterviewGoal,      
     StartGoal=@StartGoal,      
     GPGoal=@GPGoal,      
     ModifiedBy=@CreatedOrModifiedBy,      
     ModifiedDate=GETDATE()      
     WHERE UserGoalID=@UserGoalID AND      
     UserID=@UserID      
     ANd CompanyID=@CompanyID      
      
     SET @ID = @UserGoalID      
           
          
    END      
  END      
   IF(@ID>0)      
    BEGIN      
     DECLARE @CCEmail varchar(2000)      
     DECLARE @EmailTo varchar(255)      
     DECLARE @UserName  varchar(150)      
      
     ;WITH  cte (userID,ParentID) AS (      
         SELECT p.UserID      
         ,t.ParentUserID        
        FROM  UserMaster p WITH(NOLOCK)      
        INNER JOIN UserReportAuthority t WITH(NOLOCK)      
         ON t.userID=p.UserID      
        WHERE p.UserID =@UserID       
        UNION ALL      
        SELECT p.UserID      
         ,t.ParentUserID            
        FROM  UserMaster p WITH(NOLOCK)      
        INNER JOIN UserReportAuthority t WITH(NOLOCK)      
         ON t.userID=p.UserID         
        INNER JOIN cte       
         ON p.userID = cte.ParentID        
        )          
      
      SELECT   @CCEmail = STUFF( (SELECT ';' + UserEmail       
                        FROM CTE      
      INNER JOIN usermaster um WITH(NOLOCK) ON um.userID=CTE.userID      
      WHERE CTE.userID<>@userID      
                        FOR XML PATH('')),       
                        1, 1, '')      
    -- @ConfigEmails condition comment as per LAVA mail on 08/11/2025 subject is "KPI Goal For Ashish Makwana"
  ----added rajan ravat email by config key    
  --DECLARE @ConfigEmails VARCHAR(100)    
    
  --SELECT @ConfigEmails = STRING_AGG(KeyValue, ';')    
  --FROM AppConfig    
  --WHERE KeyText = 'RCI.DSDEmailReplace' AND ISNULL(KeyValue, '') <> ''    
      
  ---- Combine existing CCEmail with ConfigEmails (handling nulls)    
  --SET @CCEmail =     
  --    CASE     
  --        WHEN @CCEmail IS NULL OR @CCEmail = '' THEN @ConfigEmails    
  --        WHEN @ConfigEmails IS NULL OR @ConfigEmails = '' THEN @CCEmail    
  --        ELSE @CCEmail + ';' + @ConfigEmails    
  --    END    
              
     select @EmailTo=UserEmail,@UserName=DisplayUserName FROM UserMaster WITH(NOLOCK) WHERE UserID=@UserID      
      
      
     DECLARE @EmailBody VARCHAR(max)=NULL      
      
     SELECT @EmailBody=ViewContent FROM ViewMaster WITH(NOLOCK) WHERE ViewPath='/Views/MailTemplate/UserKpiGoal.cshtml'      
      AND CompanyID=@CompanyID      
             
     IF(@EmailBody IS NOT NULL )      
      BEGIN      
       DECLARE @EmailText varchar(max)      
             
      
             
       SET @EmailText=@EmailBody      
             
        SELECT TOP 1 @EmailText=REPLACE(      
          REPLACE(      
           REPLACE(      
            REPLACE(      
             REPLACE(      
              REPLACE(      
               REPLACE(@EmailText,'#UserName#',um.DisplayUserName)      
              ,'#GoalDuration#',CASE WHEN upg.GoalDuration=3  THEN 'Monthly'      
               WHEN upg.GoalDuration=2 THEN 'Weekly' ELSE 'Daily' END)      
             ,'#SubmissionGoal#',ISNULL(upg.SubmissionGoal,0))      
            ,'#InterviewGoal#',ISNULL(upg.InterviewGoal,0))      
           ,'#StartGoal#',ISNULL(upg.StartGoal,0))      
          ,'#GPGoal#',ISNULL(upg.GPGoal,0))      
         ,'#StartDate#',convert(varchar(12), ISNULL(upg.GoalStartDate,GETDATE()),101))      
       FROM UserPerformanceGoals UPG WITH(NOLOCK)      
        inner join UserMaster UM WITH(NOLOCK)      
         ON UM.UserID=UPG.UserID      
       WHERe UPG.UserID=@UserID order by GoalStartDate desc      
      
       DECLARE @EmailSubject VARCHAR(250)=''      
       SET @EmailSubject='KPI Goal For ' + ISNULL(@UserName,'--')      
      
       EXEC Beta_usp_IU_EmailNotificationToUser        
        @EmailTo,      
        NULL,      
        @CCEmail,      
        @EmailSubject,      
        @EmailText,      
        1,      
        55,      
        @CompanyID,              
        @ID OUTPUT       
      END      
    END      
      
  SELECT @ID      
 END TRY      
      
 BEGIN CATCH      
  EXEC dbo.Usperrorhandling      
 END CATCH;      
END

GO

