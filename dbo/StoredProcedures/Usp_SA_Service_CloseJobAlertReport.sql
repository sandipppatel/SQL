  
 CREATE PROCEDURE [dbo].[Usp_SA_Service_CloseJobAlertReport]    
-- =============================================    
-- Author:  Brijesh Dixit    
-- Create date: 10 Apr 2025    
-- Description: To send alert to AM if job close date has been passed and job is still open.../Replicated from SA    
-- =============================================    
-- Modified By:		Vaibhavi Raval      
-- Modified Date:	7 Aug 2025   
-- Description:		Fixed emailto field, It was going to Rajan and narayanji, instead it should go to account managers
-- =============================================    
 -- Add the parameters for the stored procedure here    
AS    
BEGIN    
 -- SET NOCOUNT ON added to prevent extra result sets from    
 -- interfering with SELECT statements.    
 SET NOCOUNT ON;    
    
    -- Insert statements for procedure here    
 BEGIN TRY    
  Select RM.RequirementID, RM.RequirementCloseTentativeDate, RUT.AccountManager, UM.UserEmail, CM.ClientName,    
   RM.RequirementCode, UM.DisplayUserName, JT.JobTitleText     
   Into   #ATable    
   From   RequirementMaster RM WITH(NOLOCK) INNER JOIN RequirementStatusTxn RST WITH(NOLOCK)    
   ON RM.RequirementID = RST.RequirementID    
   INNER JOIN ClientMaster CM WITH(NOLOCK) ON CM.ClientID = RM.ClientID    
   INNER JOIN JobTitleMaster JT WITH(NOLOCK) ON JT.JobTitleID = RM.JobTitleID    
   LEFT OUTER JOIN RequirementUserTxn RUT ON RUT.RequirementID = RM.RequirementID    
   LEFT OUTER JOIN UserMaster UM ON UM.UserID = RUT.AccountManager    
  WHERE RM.CompanyID = 14 AND RST.StatusID = 1 AND    
   (RM.RequirementCloseTentativeDate IS NOT NULL AND CAST(RM.RequirementCloseTentativeDate AS DATE) < CAST(GETDATE() AS DATE))    
   AND RUT.AccountManager IS NOT NULL AND RUT.AccountManager <> 0    
      
      
  declare @databases table    
  (    
      PK            int IDENTITY(1,1),     
      RequirementID    int,    
      ESubject        varchar(100),       
      EBody      varchar(MAX),    
	  JobURL  varchar(200),
	  Email		VARCHAR(255)
  )    
      
  Declare @Id int, @CNm VARCHAR(100) = NULL, @JCode VARCHAR(100) = NULL, @AMNm VARCHAR(100) = NULL, @JT VARCHAR(100) = NULL,    
  @CDt DATETIME = NULL, @SiteURL VARCHAR(200) = NULL, @AMEmail VARCHAR(255) = NULL    
      
  While (Select Count(*) From #ATable) > 0    
  Begin    
      Select Top 1 @Id = RequirementID, @CNm = ClientName, @JCode = RequirementCode, @AMNm = DisplayUserName, @JT = JobTitleText,    
   @CDt = RequirementCloseTentativeDate, @AMEmail = UserEmail From #ATable    
      
      --Do some processing here    
   DECLARE @EmailSub VARCHAR(100) = NULL, @EmailBody VARCHAR(MAX) = NULL    
   SELECT @EmailSub = SubjectLine, @EmailBody = EmailBody FROM ScheduleEmail WHERE ScheduleId = 90    
          
   SET @EmailSub = REPLACE(@EmailSub, '#ClientName#', @CNm)    
   SET @EmailSub = REPLACE(@EmailSub, '#JobCode#', @JCode)    
      
      
   SET @EmailBody = REPLACE(@EmailBody, '#AMName#', @AMNm)    
   SET @EmailBody = REPLACE(@EmailBody, '#ClientName#', @CNm)    
   SET @EmailBody = REPLACE(@EmailBody, '#JobCode#', @JCode)    
   SET @EmailBody = REPLACE(@EmailBody, '#JobTitle#', @JT)    
   SET @EmailBody = REPLACE(@EmailBody, '#CloseDate#', convert(varchar, @CDt, 101))    
      
   SET @SiteURL = (SELECT top 1 KeyValue FROM AppConfig where keytext ='TalentArbor.SiteUrl') + 'TalentManagement/Requirement/Details/'    
       
      
   INSERT INTO @databases VALUES(@Id, @EmailSub, @EmailBody, @SiteURL, @AMEmail)     
      
   DELETE FROM #ATable WHERE RequirementID = @Id    
  End    
      
  SELECT * FROM @databases;    
      
  DROP TABLE #ATable;    
 END TRY    
 BEGIN CATCH    
  EXEC uspErrorHandling;    
 END CATCH    
    
 SET NOCOUNT OFF;    
END

GO

