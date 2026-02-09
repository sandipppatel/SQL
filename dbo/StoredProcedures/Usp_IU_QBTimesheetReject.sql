
CREATE PROCEDURE [dbo].[Usp_IU_QBTimesheetReject]
-- =============================================
-- Author		: Shailesh Desai
-- Create date	: 11-06-2020
-- Description	: Insert or update Timesheet Approved or Not 
-- Parameters	: Exec [Usp_IU_QBTimesheetReject]
-- =============================================
@QBTimesheetRejectTxnID INT          = 0,
@QBTimesheetID          INT          = 0,
@IsReject               BIT          = 1,
@RejectBy               INT          = 0,
@Description            VARCHAR(500) = NULL
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
             DECLARE @ID INT= 0;
             IF @QBTimesheetRejectTxnID = 0
                 BEGIN
                     IF(NOT EXISTS
                       (
                           SELECT 1
                           FROM QBTimesheetRejectTxn WITH (NOLOCK)
                           WHERE QBTimesheetID = @QBTimesheetID
                                 AND IsReject = 1
                       ))
                         BEGIN
                             INSERT INTO [dbo].[QBTimesheetRejectTxn]
                             ([QBTimesheetID],
                              IsReject,
                              RejectBy,
                              RejectDate,
                              Description
                             )
                             VALUES
                             (@QBTimesheetID,
                              @IsReject,
                              @RejectBy,
                              GETDATE(),
                              @Description
                             );
                             SET @ID = IDENT_CURRENT('QBTimesheetRejectTxn');
                             DECLARE @EmailBodyCandidate VARCHAR(MAX)= NULL;
                             DECLARE @EmailSubjects VARCHAR(1000)= NULL;
                             DECLARE @CandidateName VARCHAR(150)= NULL;
                             DECLARE @CandidateID INT= 0;
                             DECLARE @EmploymentMasterID INT= 0;
                             DECLARE @EmailToCan VARCHAR(1000)= NULL;
                             DECLARE @EmailCC VARCHAR(1000)= NULL;
                             DECLARE @EmailBCC VARCHAR(1000)= NULL;
                             DECLARE @AMEmail VARCHAR(1000)= NULL;
                             DECLARE @Year INT, @WeekNo INT;
							 DECLARE @WeekStarDate DATE= NULL, @WeekEndDate DATE= NULL;
                             SELECT @EmailBodyCandidate = TemplateFile
                             FROM TemplateMaster WITH (NOLOCK)
                             WHERE TemplateTitle = 'TimeSheet Rejection Email';
                             SET @EmailSubjects = 'Please correct your timesheet';
                             SELECT @CandidateID = CM.CandidateID,
                                    @CandidateName = CM.FirstName,
                                    @EmailToCan = CM.Email,
                                    @EmploymentMasterID = QBT.EmploymentMasterID,
                                    @AMEmail = AMUM.UserEmail,
                                    @Year = QBT.QBTYear,
                                    @WeekNo = QBT.QBTWeekNo
									,@WeekStarDate = CONVERT(VARCHAR(12), (Select Min(QBTDated) from QBTimesheetWorkedHours QH WITH(NOLOCK) WHERE QH.QBTimesheetID = QBT.QBTimesheetID AND IsDeleted = 0), 107)
								,@WeekEndDate = CONVERT(VARCHAR(12), (Select Max(QBTDated) from QBTimesheetWorkedHours QH WITH(NOLOCK) WHERE QH.QBTimesheetID = QBT.QBTimesheetID AND IsDeleted = 0), 107)
                             FROM QBTimesheet QBT WITH (NOLOCK)
                                  INNER JOIN EmploymentMaster EM WITH (NOLOCK) ON EM.EmploymentMasterID = QBT.EmploymentMasterID
                                  INNER JOIN CandidateMaster CM WITH (NOLOCK) ON CM.CandidateID = EM.CandidateID
                                  INNER JOIN EmploymentOfferAcceptedTXN eTXN WITH (NOLOCK) ON eTXN.EmploymentMasterID = EM.EmploymentMasterID
                                  INNER JOIN OfferAcceptedTXN OAT WITH (NOLOCK) ON eTXN.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID
                                  INNER JOIN MultipleSelection MS WITH (NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID
                                  INNER JOIN Selection S WITH (NOLOCK) ON MS.SelectionID = S.SelectionID
                                  INNER JOIN RequirementMaster RM WITH (NOLOCK) ON RM.RequirementID = S.RequirementID
                                  INNER JOIN RequirementUserTxn RUT WITH (NOLOCK) ON RUT.RequirementID = RM.RequirementID
                                  INNER JOIN UserMaster AMUM WITH (NOLOCK) ON AMUM.UserID = RUT.AccountManager
                             WHERE QBT.QBTimesheetID = @QBTimesheetID;
                             
                             --SELECT @WeekStarDate = DATEADD(dd, DATEDIFF(dd, 0, DATEADD(wk, @WeekNo - 1, DATEADD(yy, @Year - 1900, 0))) / 7 * 7, 0),
                             --       @WeekEndDate = DATEADD(dd, DATEDIFF(dd, 0, DATEADD(wk, @WeekNo - 1, DATEADD(yy, @Year - 1900, 0))) / 7 * 7 + 6, 0);
                             SET @EmailToCan = @EmailToCan;
                             SET @EmailCC = @AMEmail+';timesheets@rangam.com';
                             SET @EmailBCC = 'rangamcares@rangam.com';
                             SET @EmailBodyCandidate = REPLACE(@EmailBodyCandidate, '#daterange#', CAST(@WeekStarDate AS VARCHAR)+' to '+CAST(@WeekEndDate AS VARCHAR));
                             SET @EmailBodyCandidate = REPLACE(@EmailBodyCandidate, '#CandidateName#', ISNULL(@CandidateName, ''));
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
                                  @UserID = @RejectBy,
                                  @EmailReceiveFromSvcID = NULL,
                                  @EmailStatusID = NULL,
                                  @IsInstantMail = 0,
                                  @CompanyID = 1;
                             --,@ATTACH = null

                         END;
                 END;
             SELECT @ID;
         END TRY
         BEGIN CATCH
             EXEC dbo.Usperrorhandling;
         END CATCH;
     END;

GO

