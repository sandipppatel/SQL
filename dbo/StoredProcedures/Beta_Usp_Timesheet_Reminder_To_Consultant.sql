CREATE PROCEDURE [dbo].[Beta_Usp_Timesheet_Reminder_To_Consultant]              
-- ===============================================                          
-- Author  : chaitali shinde                           
-- Create date : 25-July-2025                     
-- Description : CAB 11909 - To Send timesheet Notification to Hired payroll Consultant                           
-- ================================================              
AS              
BEGIN              
    SET NOCOUNT ON;              
              
    BEGIN TRY              
        -- Step 0: Drop temp table if exists              
        IF OBJECT_ID('tempdb..#tblConsultant') IS NOT NULL DROP TABLE #tblConsultant;              
              
        -- Step 1: Define last week's Start and End dates              
        DECLARE @LastWeekStart DATE, @LastWeekEnd DATE;              
        SET @LastWeekStart = DATEADD(DAY, 1 - DATEPART(WEEKDAY, GETDATE()), DATEADD(WEEK, -1, GETDATE())); -- Monday of last week              
        SET @LastWeekEnd = DATEADD(DAY, 6, @LastWeekStart); -- Sunday of last week              
              
        /*              
            Step 2: Get DISTINCT consultants from VW_ActiveHiredCandidates              
            who have NOT submitted timesheets for last week              
        */              
        ;WITH MissingTimesheets AS              
        (              
            SELECT               
                V.CandidateID,              
                V.ConsultantName,              
                V.Email,              
                V.EmploymentMasterID,              
                V.CompanyID,              
                GETDATE() AS ReminderDate,              
                ROW_NUMBER() OVER (PARTITION BY V.CandidateID ORDER BY V.CandidateID) AS rn        
      FROM VW_ActiveHiredCandidates V              
            --WHERE ISNULL(V.Email, '') <> ''        
   WHERE ISNULL(LTRIM(RTRIM(V.Email)), '') <> ''      
                           
        )              
        SELECT CandidateID,              
            ConsultantName,              
            Email,              
            EmploymentMasterID,              
            CompanyID,              
            ReminderDate,              
            ROW_NUMBER() OVER (ORDER BY CandidateID) AS RowID              
        INTO #tblConsultant              
        FROM MissingTimesheets              
        WHERE rn = 1;              
              
        -- Step 3: Loop through and send reminders              
        DECLARE @minRow INT = 1;              
        DECLARE @maxRow INT = (SELECT COUNT(*) FROM #tblConsultant);              
        DECLARE @EmailTo VARCHAR(255);              
        DECLARE @ConsultantName VARCHAR(255);              
        DECLARE @CandidateID INT;              
        DECLARE @CompanyID TINYINT;              
              
         
        WHILE @minRow <= @maxRow              
        BEGIN              
            SELECT               
                @CandidateID = CandidateID,              
                @EmailTo = Email,              
                @ConsultantName = ConsultantName,              
                @CompanyID = CompanyID              
            FROM #tblConsultant              
            WHERE RowID = @minRow;              
              
            -- Step 4: Get email template              
            DECLARE @EmailBody VARCHAR(MAX);              
            DECLARE @EmailSubject VARCHAR(1000);              
            SELECT               
                @EmailBody = ViewContent,              
                @EmailSubject = ViewName              
            FROM ViewMaster WITH(NOLOCK)              
            WHERE ViewPath = '/Views/MailTemplate/WeeklyTimesheetRemindertoConsultant.cshtml';              
              
            SET @EmailBody = REPLACE(@EmailBody, '#CandidateName#', ISNULL(LTRIM(RTRIM(@ConsultantName)), ''));              
                
            -- Step 5: Send email              
 DECLARE @ATTACH AS Beta_AttachmentType;              
            DECLARE @RCUserID INT = 55;              
              
  IF(@EmailTo IS NOT NULL AND LTRIM(RTRIM(@EmailTo)) <> ''      
   AND NOT EXISTS (        
       SELECT 1         
       FROM EmailToCandidate  with(nolock)       
       WHERE EmailTo = @EmailTo         
         AND CAST(EmailSentDate AS DATE) = CAST(GETDATE() AS DATE)        
         AND EmailSubject = RTRIM(LTRIM(@EmailSubject))        
   )        
)      
      
BEGIN         
    Select @EmailTo = dbo.Beta_udf_RemoveFlaggedEmails(@EmailTo);     
 if(@EmailTo IS not NULL and @EmailTo <> '')    
 begin    
 EXEC [dbo].[Beta_usp_IU_EmailToCandidate]              
                @FromEmailID = 1,              
                @EmailTo = @EmailTo,              
                @EmailSubject = @EmailSubject,              
                @EmailBody = @EmailBody,              
    @EmailSentTypeID = 1,              
                @CandidateID = @CandidateID,              
                @RequirementID = NULL,              
                @UserID = @RCUserID,              
                @EmailReceiveFromSvcID = NULL,              
                @EmailStatusID = NULL,              
                @IsInstantMail = 0,              
                @CompanyID = @CompanyID,              
                @ATTACH = @ATTACH;   
 --select @EmailTo
 end    
         
END        
        
                 
              
            SET @minRow = @minRow + 1;              
       END              
              
    END TRY              
    BEGIN CATCH              
        EXEC dbo.Usperrorhandling;              
    END CATCH              
END

GO

