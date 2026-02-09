

CREATE PROCEDURE [dbo].[Beta_usp_Career_IU_ExitInterviewCalendar]
-- =============================================
-- Author		: Kruti Tur
-- Create date	: 03/Nov/2023
--Parameter     : EXEC [Beta_usp_Career_IU_ExitInterviewCalendar] @EventsCalendarID
-- Description	: 9973 : insert or update Record of Exit interview call schedule log,Schedule interview time (2nd button in email) 
--Update History
-- =============================================
--S.NO			Date				Name				Description
--1				03-Apr-2025			Srsihti Gaur		Replace Carrer URL to TA 
-- =============================================
@EventsCalendarID      INT           = 0,
@Subject               VARCHAR(500)  = NULL,
@Description           VARCHAR(500) = NULL,
@StartDate             DATE          = NULL,
@EndDate               DATE          = NULL,
@StartTime             VARCHAR(20)   = NULL,
@EndTime               VARCHAR(20)   = NULL,
@ThemeColor            VARCHAR(20)   = NULL,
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
@UsersID VARCHAR(MAX)=NULL
,@IsModifiedParent BIT=0
,@CreatedBy             INT           = 0,
@CompanyID             TINYINT       = 0,
@SelectionID             INT           = 0,
@AMPM					VARCHAR(20)   = ''
--,@Attachment AS Beta_AttachmentType READONLY
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
             DECLARE @DDT DATETIME= NULL;
			 DECLARE @SiteUrl Varchar(150) = NULL;

			 IF @Description is null
			 BEGIN
				SET @Description = '';
			 END

			 DECLARE @RangamSiteUrl Varchar(150) = NULL;
			 DECLARE @SourceProsUrl Varchar(150) = NULL;
			 Select @SiteUrl = KeyValue from AppConfig WITH(NOLOCK) Where CompanyID =1 and KeyText = 'TalentArbor.SiteUrl';
			 
			 Select  @RangamSiteUrl= KeyValue from AppConfig WITH(NOLOCK) Where CompanyID =1 and KeyText = 'SiteURL.CRA.Rangam';
			 
			 SELECT @SourceProsUrl=KeyValue FROM AppConfig WHERE KeyText='SiteURL.Old' AND CompanyID = @CompanyID
			 DECLARE @TREmail VARCHAR(1500)=NULL
			 DECLARE @CompanyName varchar(255) = NULL
			 Declare @RequirementID INT,@CandidateID INT,@RequirementCode Varchar(100),@CandidateName Varchar(100);
			 DECLARE @CandidateIDText varchar(255) = cast(@CandidateID as varchar(255))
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
			 
			From Selection SS WITH(NOLOCK)
			 Inner Join CandidateMaster CM WITH(NOLOCK) ON CM.CandidateID = SS.CandidateID
			 Inner Join RequirementMaster RM WITH(NOLOCK) ON RM.RequirementID = SS.RequirementID
			 WHERE SS.SelectionID = @SelectionID

			 SET @CompanyName = (SELECT CompanyName FROM Companymaster WITH(NOLOCK) WHERE CompanyID = @CompanyID)
			 SET @Description = REPLACE( 
										  REPLACE( @Description + ' #CandidateName# On #ReqCode#',
																'#CandidateName#' ,
																'<a href="'+@SiteUrl+'/TalentManagement/Candidate/Details/'+ LTRIM(STR(@CandidateID)) +'" style="text-decoration: underline;" target="_blank">' + ISNULL(@CandidateName,'-') + '</a>' )
												,'#ReqCode#' ,
												'<a href="'+@SiteUrl+'/TalentManagement/Requirement/Details/'+ LTRIM(STR(@RequirementID)) +'" style="text-decoration: underline;" target="_blank">' + ISNULL(@RequirementCode,'-') + '</a>')
																		  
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
					SELECT EventsInvitationID FROM EventsInvitation WITH(NOLOCK) WHERE EventsCalendarID=@EventsCalendarID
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
				IF(NOT EXISTS(SELECT 1 FROM dbo.EventsFollowUp  WITH(NOLOCK) WHERE EventsCalendarID = @EventsCalendarID AND CompanyID = @CompanyID))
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
			@TimeZone varchar(100) = '',@RecruiterName Varchar(100) = '',@ClientName varchar(250) = '',@RangamCareExecutive varchar(255) = 'Naimesh Motawala',@UserID int = 1132, @RecruiterEmailID varchar(255) = 'Naimeshm@rangam.com';			

			DECLARE @RangamCareerSiteUrl VARCHAR(500), @EmailSubject VARCHAR(1000)= '', @EmailBodyOrg NVARCHAR(MAX)= '';
             SELECT @EmailSubject = TemplateTitle,
                    @EmailBodyOrg = TemplateFile
             FROM TemplateMaster WITH (NOLOCK)
             WHERE TemplateID = 130;
			 SELECT @EmailBodyOrg = ViewContent, @EmailSubject = ViewName
		FROM ViewMaster WITH (NOLOCK)
		WHERE ViewPath = '/Views/MailTemplate/RequestCallForExitInterview.cshtml' AND CompanyID = @CompanyID;
			 

			 SELECT	TOP 1 
				@CandidateID = CM.CandidateID,
				@ClientName = ClientM.ClientName,
				@CandidateName = CONCAT(CM.FirstName, ' ' , CM.LastName) ,
				@ToEmail = CM.Email,				
				@EmailCC = CONCAT(CONCAT(UM.UserEmail,';',TLUM.UserEmail),';', @TREmail),
				@JobTitle = JTM.JobTitleText
			FROM Selection S WITH(NOLOCK)				
			INNER JOIN vw_CandidateBasicDetail CM WITH(NOLOCK) ON  CM.CandidateID=S.CandidateID
			INNER JOIN RequirementMaster RM WITH(NOLOCK) ON  RM.RequirementID=S.RequirementID
			left JOIN RequirementUserTxn RUT WITH(NOLOCK) ON RUT.RequirementID = RM.RequirementID
			left JOIN UserMaster UM WITH(NOLOCK) ON UM.UserID = RUT.AccountManager	
			left JOIN UserMaster TLUM WITH(NOLOCK) ON TLUM.UserID = RUT.TeamLead	
			Left Join JobTitleMaster JTM WITH(NOLOCK)  ON JTM.JobTitleID = RM.JobTitleID
			LEFT JOIN Requirementassigntxn RAT WITH(NOLOCK) ON RAT.RequirementID = RM.RequirementID
		    Left Join ClientMaster ClientM WITH(NOLOCK) ON ClientM.ClientID = RM.ClientID		
				 INNER JOIN SingleSelection SS WITH(NOLOCK) ON S.SelectionID = SS.SelectionID
			WHERE S.SelectionID = @SelectionID AND S.CompanyID = @CompanyID	
			--AND IsPrimary = 1

			DECLARE @ID INT= 0;

			SELECT @Subject = @EmailSubject;

			SET @Date = STUFF(CONVERT(VARCHAR(12), @StartDate, 107), 1,3,DATENAME(month,@StartDate))
			
			SET @Times = Concat(CONVERT(VARCHAR(5), @StartTime, 108) , ' ' ,  RIGHT(CONVERT(VARCHAR(30), @AMPM, 9),2))

			SET @TimeZone = 'Eastern Standard Time'
			DECLARE @Ext VARCHAR(5)=NULL
		DECLARE @CurrentUserEmail VARCHAR(255)=NULL
		DECLARE @CurrentUserName VARCHAR(50)=''
		DECLARE @LoginUserEmail VARCHAR(50)=''
		DECLARE @WorkPhone VARCHAR(20)=''
		DECLARE @FromEmailID INT=0

		IF OBJECT_ID('tempdb..#UserTemp') IS NOT NULL
                 BEGIN
                     DROP TABLE #UserTemp;
                 END;

				CREATE TABLE #UserTemp
				(
					Extension VARCHAR(5),
					FromEmailID INT,
					CurrentUserEmail VARCHAR(255),
					CurrentUserName VARCHAR(50),
					LoginUserEmail VARCHAR(50),
					UserCellNo VARCHAR(20),
					UserWorkPhone VARCHAR(20),
				)
		INSERT INTO #UserTemp EXEC Beta_usp_Get_UserSignatureByUserID @UserID, @CompanyID


		SELECT 
			@Ext=Extension
			,@FromEmailID=FromEmailID
			,@CurrentUserEmail=CurrentUserEmail
			,@CurrentUserName=CurrentUserName 
			,@LoginUserEmail=LoginUserEmail
			,@WorkPhone=UserWorkPhone
			FROM #UserTemp

		SET @EmailBodyOrg =REPLACE(@EmailBodyOrg,'#ExtNo#','Ext:'+ ISNULL(@Ext,''))
		SET @EmailBodyOrg =REPLACE(@EmailBodyOrg,'#UserEmail#',ISNULL(@CurrentUserEmail,''))
		SET @EmailBodyOrg =REPLACE(@EmailBodyOrg,'#UserName#',ISNULL(@CurrentUserName,''))		
		--SET @EmailBodyOrg =REPLACE(@EmailBodyOrg,'#UserDirectPhone#',CASE WHEN @WorkPhone IS NOT NULL AND @WorkPhone<>'908-704-8843' THEN '<b>Direct Phone :</b>'+@WorkPhone ELSE '' END)


						SET @EmailBodyOrg = REPLACE(@EmailBodyOrg, '#CandidateName#', ISNULL(@CandidateName,''));                        
					    SET @EmailBodyOrg = REPLACE(@EmailBodyOrg, '#JobTitle#', ISNULL(@JobTitle,''));
					   SET @EmailBodyOrg = REPLACE(@EmailBodyOrg, '#RecruiterName#', ISNULL(@RecruiterName,''));
						SET @EmailBodyOrg = REPLACE(@EmailBodyOrg, '#Date#', ISNULL(@Date,''));
						SET @EmailBodyOrg = REPLACE(@EmailBodyOrg, '#Time#', ISNULL(@Times,''));
						SET @EmailBodyOrg = REPLACE(@EmailBodyOrg, '#TimeZone#', ISNULL(@TimeZone,''));
						SET @EmailBodyOrg = REPLACE(@EmailBodyOrg, '#ClientName#', ISNULL(@ClientName,''));
						SET @EmailBodyOrg = REPLACE(@EmailBodyOrg, '#RangamCareExecutive#', ISNULL(@RangamCareExecutive,''));
						SET @EmailBodyOrg =REPLACE(@EmailBodyOrg,'#CompanyName#', ISNULL(@CompanyName,''));
						SET @EmailBodyOrg = REPLACE(@EmailBodyOrg, '#AddToCalendarUrl#',@RangamSiteUrl+'/CandidateCallRequest/AddToCalendar?EventID='+ LTRIM(STR(@EventsCalendarID)))
                     
                     ------- Select 'Insert into EmailToCandidate' , @EmailBody

				--Declare @ATTACH AS Beta_AttachmentType;
				--SET @ATTACH=@Attachment;
				
				EXEC [dbo].[Beta_usp_IU_EmailToCandidate]
					  @FromEmailID = @FromEmailID,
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
					  @CompanyID = @CompanyID;
					  --@ATTACH = @Attachment;                   

-- Send Notification to Recruiter 
 SELECT @EmailBodyOrg = ViewContent, @EmailSubject = ViewName
		FROM ViewMaster WITH (NOLOCK)
		WHERE ViewPath = '/Views/MailTemplate/ExecutiveCallForExitInterview.cshtml' AND CompanyID = @CompanyID;

		IF OBJECT_ID('tempdb..#UserTemp1') IS NOT NULL
                 BEGIN
                     DROP TABLE UserTemp1;
                 END;

				CREATE TABLE #UserTemp1
				(
			
					Extension VARCHAR(5),
					FromEmailID INT,
					CurrentUserEmail VARCHAR(255),
					CurrentUserName VARCHAR(50),
					LoginUserEmail VARCHAR(50),
					UserCellNo VARCHAR(20),
					UserWorkPhone VARCHAR(20),
				)
		INSERT INTO #UserTemp1 EXEC Beta_usp_Get_UserSignatureByUserID 1, @CompanyID
		SELECT 
			@Ext=Extension
			,@FromEmailID=FromEmailID
			,@CurrentUserEmail=CurrentUserEmail
			,@CurrentUserName=CurrentUserName 
			,@LoginUserEmail=LoginUserEmail
			,@WorkPhone=UserWorkPhone
			FROM #UserTemp1

			SET @EmailBodyOrg = REPLACE(@EmailBodyOrg, '#CandidateName#', ISNULL(@CandidateName,''));  
			SET @EmailBodyOrg=REPLACE(@EmailBodyOrg,'#CandidateNameURL#', ISNULL(@SourceProsUrl+'en-us/Front/Candidate/Details/'+LTRIM(STR(@CandidateID)),''));                      
			SET @EmailBodyOrg =REPLACE(@EmailBodyOrg,'#ExtNo#','Ext:'+ ISNULL(@Ext,''))
			SET @EmailBodyOrg =REPLACE(@EmailBodyOrg,'#UserEmail#',ISNULL(@CurrentUserEmail,''))
			SET @EmailBodyOrg =REPLACE(@EmailBodyOrg,'#UserName#',ISNULL(@CurrentUserName,''))		
			SET @EmailBodyOrg =REPLACE(@EmailBodyOrg,'#UserDirectPhone#',CASE WHEN @WorkPhone IS NOT NULL AND @WorkPhone<>'908-704-8843' THEN '<b>Direct Phone :</b>'+@WorkPhone ELSE '' END)

					    SET @EmailBodyOrg = REPLACE(@EmailBodyOrg, '#HRName#', ISNULL(@RecruiterName,''));
						SET @EmailBodyOrg = REPLACE(@EmailBodyOrg, '#Date#', ISNULL(@Date,''));
						SET @EmailBodyOrg = REPLACE(@EmailBodyOrg, '#Time#', ISNULL(@Times,''));

							 EXEC Beta_usp_IU_EmailNotificationToUser
            	                    @RecruiterEmailID,
            	                    NULL,
				                    null,
            	                    @EmailSubject,
            	                    @EmailBodyOrg,
            	                    @FromEmailID,
            	                    @UserID,
            	                    @CompanyID,                                
            	                    @ID OUTPUT 

			DECLARE @Time DATETIME;

			SET @Time = @StartDate
 
			INSERT INTO [dbo].CloudNotification
					(IsSend,
					UserID,
					CandidateID,
					CandidateName,
					RequirementID,
					RequirementCode,
					NotificationRequestDateTime,
					NotificationID
					)
			Values(0
				,@CreatedBy
				,@CandidateID
				,@CandidateName
				,@RequirementID
				,@RequirementCode
				,@Time
				,18)

             SELECT @EventsCalendarID;

             SET NOCOUNT OFF;
         END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;
         END CATCH;
     END;

GO

