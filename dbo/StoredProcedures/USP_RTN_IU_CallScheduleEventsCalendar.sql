
CREATE PROCEDURE [dbo].[USP_RTN_IU_CallScheduleEventsCalendar]
-- =============================================
-- Author		: Sandip Patel
-- Create date	: 20/Aug/2021
-- Description	: insert or update Record of Event details log
-- =============================================
-- Change History -----------------------------------------
-- =============================================
/*
	SrNo,	UpdatedBy		DAte			Desc.
	1		Sandip Patel.	20/Aug/2021		Created SP
*/
-- =============================================
--DECLARE 
@EventsCalendarID		INT				= 0,
@Subject				VARCHAR(500)	= NULL,
@Description			VARCHAR(500)	= NULL,
@StartDate				DATE			= NULL,
@StartTime				VARCHAR(20)		= NULL,
@CandidateID            INT				= 0,
@RequirementID          INT				= 0

AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
             DECLARE @DDT DATETIME= NULL;
			 DECLARE @SiteUrl Varchar(150) = NULL,
				@SelectionID INT = 0,
				@EndDate				DATE          = NULL,
				@EndTime               VARCHAR(20)   = NULL,
				@ThemeColor            VARCHAR(20)   = '#2c3e50',
				@IsFullDay             BIT           = 0,
				@IsRecurring           BIT           = 0,
				@EventsRecurringTypeID INT           = 0,
				@RStartTime            VARCHAR(20)   = NULL,
				@REndTime              VARCHAR(20)   = NULL,
				@RepeatDays            INT           = 1,
				@RepeatWeeks           INT           = 1,
				@WeekDay               VARCHAR(20)   = NULL
				, --'1,2,3'
				@RepeatMonthDays       INT           = 1, --day of month
				@RepeatMonths          INT           = 1
				, -- 99
				@RepeatYearDays        INT           = 1,
				@RepeatYearMonths      INT           = 1,
				@RepeatYears           INT           = 1,
				@REndDate              DATE          = NULL,
				@CompanyID				TINYINT       = 0,
				@AMPM					VARCHAR(20)   = '',
				@IsModifiedParent		BIT=0,
				@UsersID				VARCHAR(MAX)	=NULL,
				@CreatedBy				INT				= 55;
			 
			 Select @SiteUrl = KeyValue from AppConfig WITH(NOLOCK) Where CompanyID =1 and KeyText = 'SiteURL';

			 DECLARE @TREmail VARCHAR(1500)=NULL

			 Declare @RequirementCode Varchar(100),@CandidateName Varchar(100);

			 Select @RequirementID = SS.RequirementID
					,@CandidateID = SS.CandidateID
					,@RequirementCode = RM.RequirementCode
					,@CandidateName = isnull(CM.FirstName, '')+' '+isnull(CM.LastName, '') 
					,@TREmail = (SELECT STUFF((
						Select ';'+ TR.UserEmail from RequirementAssignTxn RAT WITH(NOLOCK)
						 LEFT JOIN UserMaster TR WITH(NOLOCK) ON RAT.UserID=TR.UserID			   
						   where RAT.RequirementID = SS.RequirementID and rat.IsRequirementAssignedActive=1 and tr.IsActive=1
						   FOR XML PATH('')
						),1,1,''))
					,@SelectionID = SS.SelectionID
					,@CompanyID = ss.CompanyID
					,@UsersID = (Select Convert(varchar(50),MS.UserID) +','+ Convert(varchar(50),TeamLead) +','+  Convert(varchar(50),AccountManager) 
							FROM RequirementUserTxn RUT WITH(NOLOCK) Where RUT.RequirementID = SS.RequirementID )
			From Selection SS WITH(NOLOCK)
			 Inner Join CandidateMaster CM WITH(NOLOCK) ON CM.CandidateID = SS.CandidateID
			 Inner Join RequirementMaster RM WITH(NOLOCK) ON RM.RequirementID = SS.RequirementID
			 LEFT JOIN MultipleSelection MS WITH (NOLOCK) ON MS.SelectionID = ss.SelectionID
			 WHERE SS.RequirementID = @RequirementID and SS.CandidateID = @CandidateID 
					AND MS.ActionTaken = 1


			 
			 SET @Description = REPLACE( 
										  REPLACE( @Description + ' #CandidateName# On #ReqCode#',
																'#CandidateName#' ,
																'<a href="'+@SiteUrl+'/Candidate/Details/'+ LTRIM(STR(@CandidateID)) +'" style="text-decoration: underline;" target="_blank">' + ISNULL(@CandidateName,'-') + '</a>' )
												,'#ReqCode#' ,
												'<a href="'+@SiteUrl+'/Requirement/Details/'+ LTRIM(STR(@RequirementID)) +'" style="text-decoration: underline;" target="_blank">' + ISNULL(@RequirementCode,'-') + '</a>')
																		  
			SET @Subject = @CandidateName + ' Request For Call';

             IF(NOT EXISTS
               (
                   SELECT 1
                   FROM dbo.EventsCalendar
                   WHERE EventsCalendarID = @EventsCalendarID
                         AND CompanyID = @CompanyID
               ))
                 BEGIN
                     INSERT INTO EventsCalendar
                     ([Subject],
                      [Description],
                      StartDate,
                      EndDate,
                      StartTime,
                      EndTime,
                      ThemeColor,
                      IsFullDay,
                      IsRecurring,
                      CreatedBy,
                      CreatedDate,
                      CompanyID
                     )
                     VALUES
                     (@Subject,
                      @Description,
                      @StartDate,
                      @EndDate,
                      @StartTime,
                      @EndTime,
                      @ThemeColor,
                      @IsFullDay,
                      @IsRecurring,
                      @CreatedBy,
                      GETDATE(),
                      @CompanyID
                     );
                     SET @EventsCalendarID = IDENT_CURRENT('EventsCalendar');
                 END;
             ELSE
                 BEGIN
					--check if parent update 
					IF @IsModifiedParent=0
						BEGIN
							UPDATE EventsCalendar
							SET ParentEventsCalendarID =NULL,IsRecurring=0
							WHERE EventsCalendarID = @EventsCalendarID;
						END
						SET @Subject = @CandidateName + ' Request For Call';

                     UPDATE EventsCalendar
                       SET
                           [Subject] = @Subject,
                           [Description] = @Description,
                           [StartDate] = @StartDate,
                           [EndDate] = @EndDate,
						   [StartTime] = @StartTime,
						   [EndTime] = @EndTime,
                           [ThemeColor] = @ThemeColor,
                           [IsFullDay] = @IsFullDay
                     WHERE [CompanyID] = @CompanyID
                           AND EventsCalendarID = @EventsCalendarID;
                 END;
             
			 
			 IF @UsersID IS NOT NULL AND @EventsCalendarID>0
				BEGIN
					--delete the remove user from meeting
					DELETE FROM EventsInvitation WHERE EventsInvitationID IN(
					SELECT EventsInvitationID FROM EventsInvitation WHERE EventsCalendarID=@EventsCalendarID
					AND UserID NOT IN(
					SELECT um.UserID
					FROM dbo.Split(@UsersID, ',') X
					INNER JOIN UserMaster um on LOWER(um.DisplayUserName)=LOWER(LTRIM(x.Data))
					))
					--insert the user if new invitation
					INSERT INTO EventsInvitation(UserID,EventsCalendarID,Response,DateSent,RespondDate,ModeSent,CompanyID)
					SELECT um.UserID,@EventsCalendarID,NULL,GETDATE(),NULL,NULL,@CompanyID
					FROM dbo.Split(@UsersID, ',') X
					INNER JOIN UserMaster um ON LOWER(um.UserID)=LOWER(LTRIM(x.Data))
					LEFT JOIN EventsInvitation EI WITH(NOLOCK)
						ON um.UserID=EI.UserID and EI.EventsCalendarID=@EventsCalendarID
					WHERE  EI.UserID IS NULL 

				END
			 ELSE
				BEGIN
					DELETE EventsInvitation WHERE EventsCalendarID=@EventsCalendarID
				END


			IF @SelectionID > 0
			BEGIN
				IF(NOT EXISTS(SELECT 1 FROM dbo.EventsFollowUp WHERE EventsCalendarID = @EventsCalendarID AND CompanyID = @CompanyID))
				BEGIN
					INSERT INTO EventsFollowUp
								(EventsCalendarID,
									SelectionID,
									FollowUpTypeID,
									CompanyID)
					Values( @EventsCalendarID, 
								@SelectionID, 
								10, 
								@CompanyID)
				END
			END					

			DECLARE @ToEmail VARCHAR(250)= '',@FirstName Varchar(50) = '',@EmailCC Varchar(250) = '',@Date varchar(50)  = '',@JobTitle Varchar(500) = null,@Times varchar(100) = '',
			@TimeZone varchar(100) = '',@RecruiterName Varchar(100) = '';			

			DECLARE @RangamCareerSiteUrl VARCHAR(500), @EmailSubject VARCHAR(1000)= '', @EmailBodyOrg VARCHAR(MAX)= '';
             SELECT @EmailSubject = TemplateTitle,
                    @EmailBodyOrg = TemplateFile
             FROM TemplateMaster WITH (NOLOCK)
             WHERE TemplateID = 106;

			 SELECT	TOP 1 
				@CandidateID = CM.CandidateID,
				@CandidateName = CM.FirstName,
				@ToEmail = CM.Email,				
				@EmailCC = CONCAT(CONCAT(UM.UserEmail,';',TLUM.UserEmail),';', @TREmail),
				@JobTitle = JTM.JobTitleText,
				@RecruiterName = ISNULL(RCNM.DisplayUserName,TLUM.DisplayUserName)				
			FROM Selection S WITH(NOLOCK)				
			INNER JOIN vw_CandidateBasicDetail CM WITH(NOLOCK)
				ON  CM.CandidateID=S.CandidateID
			INNER JOIN RequirementMaster RM WITH(NOLOCK)
				ON  RM.RequirementID=S.RequirementID
			left JOIN RequirementUserTxn RUT WITH(NOLOCK)
				ON RUT.RequirementID = RM.RequirementID
			left JOIN UserMaster UM WITH(NOLOCK)
				ON UM.UserID = RUT.AccountManager	
			left JOIN UserMaster TLUM WITH(NOLOCK)
				ON TLUM.UserID = RUT.TeamLead	
			Left Join JobTitleMaster JTM WITH(NOLOCK) 
				ON JTM.JobTitleID = RM.JobTitleID
			Left Join MultipleSelection MS WITH(NOLOCK)
				ON MS.SelectionID = S.SelectionID AND MS.ActionTaken = 1 AND MS.userID not in(55,1582,1560)--auto user ID
			LEFT JOIN Requirementassigntxn RAT WITH(NOLOCK) 
				ON RAT.RequirementID = RM.RequirementID
			Left Join UserMaster RCNM WITH(NOLOCK) 
				ON RCNM.UserID = RAT.UserID						
			WHERE S.SelectionID = @SelectionID
				  AND S.CompanyID = @CompanyID	
				  AND IsPrimary = 1

			DECLARE @ID INT= 0;

			SELECT @Subject = @EmailSubject;

			SET @Date = STUFF(CONVERT(VARCHAR(12), @StartDate, 107), 1,3,DATENAME(month,@StartDate))
			
			SET @Times = Concat(CONVERT(VARCHAR(5), @StartTime, 108) , ' ' ,  RIGHT(CONVERT(VARCHAR(30), @AMPM, 9),2))

			SET @TimeZone = 'Eastern Standard Time'

						SET @EmailBodyOrg = REPLACE(@EmailBodyOrg, '#CandidateName#', ISNULL(@CandidateName,''));                        
					    SET @EmailBodyOrg = REPLACE(@EmailBodyOrg, '#JobTitle#', ISNULL(@JobTitle,''));
					    SET @EmailBodyOrg = REPLACE(@EmailBodyOrg, '#RecruiterName#', ISNULL(@RecruiterName,''));
						SET @EmailBodyOrg = REPLACE(@EmailBodyOrg, '#Date#', ISNULL(@Date,''));
						SET @EmailBodyOrg = REPLACE(@EmailBodyOrg, '#Time#', ISNULL(@Times,''));
						SET @EmailBodyOrg = REPLACE(@EmailBodyOrg, '#TimeZone#', ISNULL(@TimeZone,''));
                     
                     ------- Select 'Insert into EmailToCandidate' , @EmailBody

				Declare @ATTACH AS Beta_AttachmentType;
				DECLARE @EToCand Table (EtoCandidate INT) 

				Insert into @EToCand (EtoCandidate)
				EXEC [dbo].[Beta_usp_IU_EmailToCandidate]
					  @FromEmailID = 1,
					  @EmailTo = @ToEmail,
					  @CCTo = @EmailCC,
					  @EmailSubject = @Subject,
					  @EmailBody = @EmailBodyOrg,
					  @EmailSentTypeID = 1,
					  @CandidateID = @CandidateID,
					  @RequirementID = NULL,
					  @UserID = 55,
					  @EmailReceiveFromSvcID = NULL,
					  @EmailStatusID = NULL,
					  @IsInstantMail = 0,
					  @CompanyID = @CompanyID,
					  @ATTACH = @ATTACH;                     


				----- Notification sent to mobile user (Candidate)
				DECLARE @Time Datetime = getdate() ;
 
						INSERT INTO [dbo].RTNCloudNotification
								(IsSend,
								ActionID,
								CandidateID,
								RequirementID,
								NotificationRequestDateTime,
								NotificationID,
								EventsCalendarID
								)
						 
							Select 0
								,17
								,@CandidateID
								,@RequirementID
								,@Time
								,20
								,@EventsCalendarID
								 




             SELECT @EventsCalendarID as EventsCalendarID;

             SET NOCOUNT OFF;
         END TRY
         BEGIN CATCH
             SELECT 0 as EventsCalendarID;
             EXEC uspErrorHandling;
         END CATCH;
     END;

GO

