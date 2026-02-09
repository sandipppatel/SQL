  
CREATE PROCEDURE [dbo].[Usp_IU_QBTimesheetApprovedByHM]  
-- =============================================  
-- Author  : Shailesh Desai  
-- Create date : 01-07-2020  
-- Description : Insert or update Timesheet Approved or Not   
-- Parameters : Exec [Usp_IU_QBTimesheetApprovedByHM]  
-- Revised  : by Vaibhavi on 12 Jun 2025 - Add WDSM Email to Distribution for "Your timesheet was approved" request by Ron  https://intranet.rangam.com/CabMaster/Edit?feedbackId=11255
-- =============================================  
@QBTimesheetApprovedTxnID INT          = 0,  
@QBTimesheetID            INT          = 0,  
@IsApproved               BIT          = 1,  
@ApprovedBy               INT          = 0,  
@Description              VARCHAR(500) = NULL  
AS  
     BEGIN  
         BEGIN TRY  
             SET NOCOUNT ON;  
             DECLARE @ID INT= 0;  
             IF @QBTimesheetApprovedTxnID IS NOT NULL  
                OR @QBTimesheetApprovedTxnID > 0  
                 BEGIN  
                     IF(NOT EXISTS  
                       (  
                           SELECT 1  
                           FROM QBTimesheetApprovedTxn WITH (NOLOCK)  
                           WHERE QBTimesheetID = @QBTimesheetID  
                                 AND IsApproved = @IsApproved  
                       ))  
                         BEGIN  
                             INSERT INTO [dbo].[QBTimesheetApprovedTxn]  
                             ([QBTimesheetID],  
                              [IsApproved],  
                              [ApprovedBy],  
                              [ApprovedDate],  
                              [Description]  
                             )  
                             VALUES  
                             (@QBTimesheetID,  
                              @IsApproved,  
                              @ApprovedBy,  
                              GETDATE(),  
                              @Description  
                             );  
                             SET @ID = IDENT_CURRENT('QBTimesheetApprovedTxn');  
                             DECLARE @EmailBodyCandidate NVARCHAR(MAX)= NULL;  
                             DECLARE @EmailSubjects VARCHAR(1000)= NULL;  
                             DECLARE @CandidateName VARCHAR(150)= NULL;  
                             DECLARE @CandidateID INT= 0;  
                             DECLARE @EmailToCan VARCHAR(1000)= NULL;  
                             DECLARE @AMEmail VARCHAR(1000)= NULL;  
                             DECLARE @EmailCC VARCHAR(1000)= NULL;  
                             DECLARE @EmailBCC VARCHAR(1000)= NULL;  
                             DECLARE @Year INT, @WeekNo INT;  
        DECLARE @WeekStarDate DATE= NULL, @WeekEndDate DATE= NULL;  
                             SELECT @EmailBodyCandidate = TemplateFile  
                             FROM TemplateMaster WITH (NOLOCK)  
                             WHERE TemplateTitle = 'TimeSheet Approved Email';  
                             SET @EmailSubjects = 'Your timesheet was approved';  
                             SELECT @CandidateID = CM.CandidateID,  
                                    @CandidateName = CM.FirstName,  
                                    @EmailToCan = CM.Email,  
                                    @AMEmail = AMUM.UserEmail,  
                                    @Year = QBT.QBTYear,  
                                    @WeekNo = QBT.QBTWeekNo  
         ,@WeekStarDate = CONVERT(VARCHAR(12), (Select Min(QBTDated) from QBTimesheetWorkedHours QH WITH(NOLOCK) WHERE QH.QBTimesheetID = QBT.QBTimesheetID AND IsDeleted = 0), 107)  
        ,@WeekEndDate = CONVERT(VARCHAR(12), (Select Max(QBTDated) from QBTimesheetWorkedHours QH WITH(NOLOCK) WHERE QH.QBTimesheetID = QBT.QBTimesheetID AND IsDeleted = 0), 107)  
          
                             FROM QBTimesheet QBT WITH (NOLOCK)  
                                  INNER JOIN EmploymentMaster EM WITH (NOLOCK) ON EM.EmploymentMasterID = QBT.EmploymentMasterID  
                                  INNER JOIN CandidateMaster CM WITH (NOLOCK) ON CM.CandidateID = EM.CandidateID  
                                  INNER JOIN EmploymentOfferAcceptedTXN EOATxn WITH (NOLOCK) ON EOATxn.EmploymentMasterID = EM.EmploymentMasterID  
                                  INNER JOIN OfferAcceptedTXN OAT WITH (NOLOCK) ON OAT.OfferAcceptedTXNID = EOATxn.OfferAcceptedTXNID  
                                  INNER JOIN Multipleselection MS WITH (NOLOCK) ON MS.MultipleSelectionID = OAT.MultipleSelectionID  
                                  INNER JOIN Selection S WITH (NOLOCK) ON S.SelectionID = MS.SelectionID  
                                  INNER JOIN RequirementUserTxn RUT WITH (NOLOCK) ON RUT.RequirementID = S.RequirementID  
                                  INNER JOIN UserMaster AMUM WITH (NOLOCK) ON AMUM.UserID = RUT.AccountManager  
                             WHERE QBT.QBTimesheetID = @QBTimesheetID;  
                             SET @EmailToCan = @EmailToCan;  
                             SET @EmailCC = @AMEmail+';timesheets@rangam.com;wdsm@rangam.com';  
                             SET @EmailBCC = 'accounting@rangam.com;danielle@rangam.com;rangamcares@rangam.com';  
                               
                             --SELECT @WeekStarDate = DATEADD(dd, DATEDIFF(dd, 0, DATEADD(wk, @WeekNo - 1, DATEADD(yy, @Year - 1900, 0))) / 7 * 7, 0),  
                             --       @WeekEndDate = DATEADD(dd, DATEDIFF(dd, 0, DATEADD(wk, @WeekNo - 1, DATEADD(yy, @Year - 1900, 0))) / 7 * 7 + 6, 0);  
                             SET @EmailBodyCandidate = REPLACE(@EmailBodyCandidate, '#CandidateName#', ISNULL(@CandidateName, ''));  
                             SET @EmailBodyCandidate = REPLACE(@EmailBodyCandidate, '#daterange#', CAST(@WeekStarDate AS VARCHAR)+' to '+CAST(@WeekEndDate AS VARCHAR));  
                             IF @Description IS NULL  
                                OR @Description = ''  
                                 BEGIN  
                                     SET @Description = '--';  
                                 END;  
                             SET @EmailBodyCandidate = REPLACE(@EmailBodyCandidate, '#ReasonText#', ISNULL(@Description, '--'));  
                             EXEC [dbo].[Beta_usp_IU_EmailToCandidate]  
                                  @FromEmailID = 1,  
                                  @EmailTo = @EmailToCan,  
                                  @CCTo = @EmailCC,  
                                  @BCCTo = @EmailBCC,  
                                  @EmailSubject = @EmailSubjects,  
                                  @EmailBody = @EmailBodyCandidate,  
                                  @EmailSentTypeID = 1,  
                                  @CandidateID = @CandidateID,  
                                  @RequirementID = NULL,  
                                  @UserID = @ApprovedBy,  
                                  @EmailReceiveFromSvcID = NULL,  
                                  @EmailStatusID = NULL,  
                                  @IsInstantMail = 0,  
                                  @CompanyID = 1  
         --,@ATTACH = null  
  
                         END;  
                     ELSE  
                         BEGIN  
                             UPDATE [dbo].[QBTimesheetApprovedTxn]  
                               SET  
                                   [QBTimesheetID] = @QBTimesheetID,  
                                   [IsApproved] = @IsApproved,  
                                   [ApprovedBy] = @ApprovedBy,  
                                   [ApprovedDate] = GETDATE(),  
                                   [Description] = @Description  
                             WHERE QBTimesheetID = @QBTimesheetID;  
                             SELECT @ID = [QBTimesheetApprovedTxnID]  
                             FROM [dbo].[QBTimesheetApprovedTxn]  
                             WHERE QBTimesheetID = @QBTimesheetID  
                                   AND IsApproved = @IsApproved;  
                         END;  
                 END;  
             SELECT @ID;  
         END TRY  
         BEGIN CATCH  
             EXEC dbo.Usperrorhandling;  
         END CATCH;  
     END;

GO

