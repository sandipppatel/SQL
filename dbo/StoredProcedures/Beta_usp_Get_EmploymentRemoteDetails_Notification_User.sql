CREATE PROCEDURE [Beta_usp_Get_EmploymentRemoteDetails_Notification_User] 

/*
Author		: SWETA RANA
Created On	: 21-4-2020
Description	: Notification for COVID-19 Details
Parameters	: EXEC [Beta_usp_Get_EmploymentRemoteDetails_Notification_User] 1,1
*/
	
@EmploymentRemoteDetailsID INT     = 0,
@CompanyID                 TINYINT = 0
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
             DECLARE @EmailBody VARCHAR(MAX)= '', @CandidateName VARCHAR(150)= '', @ClientName VARCHAR(250)= '', @RequirementCode VARCHAR(50)= '', @EmailSubject VARCHAR(200)= NULL, @UserEmail VARCHAR(2000)= NULL, @IsRemote INT= 0, @StartDate VARCHAR(50)= NULL, @EndDate VARCHAR(50)= NULL, @IsRequiredOffsiteOnsite INT= 0, @IsEssential BIT= 0, @IsSysmptomsVisible INT= 0, @TLMEmail VARCHAR(255)= NULL, @AMEmail VARCHAR(255)= NULL, @CandidateID INT= 0, @RequirementID INT= 0, @UserID INT= 0, @ClientAccountTypeID INT= 0, @SourceProsUrl VARCHAR(500);
              DECLARE @Comment VARCHAR(MAX)= '';
		   SELECT @SourceProsUrl = KeyValue
             FROM AppConfig
             WHERE CompanyID = 1
                   AND KeyText = 'SiteURL'; 

             --GET Sunshine Act Details
             SELECT @CandidateID = CM.CandidateID,
                    @CandidateName = Cm.CandidateName,
                    @AMEmail = ACname.UserEmail,
                    @TLMEmail = TeamLead.UserEmail,
                    @ClientName = ISNULL(Client.ClientName, ''),
                    @RequirementCode = ISNULL(RM.RequirementCode, ''),
                    @ClientAccountTypeID = Client.ClientAccountTypeID,
                    @UserID = ISNULL(ERD.CreatedBy, 0),
                    @IsRemote = ERD.IsRemote,
                    @IsEssential = ERD.IsEssential,
                    @IsRequiredOffsiteOnsite = ERD.IsRequiredOffSite,
                    @IsSysmptomsVisible = ERD.IsSymptomsVisible,
                    @RequirementID = RM.RequirementID,
				@StartDate=ISNULL(CONVERT(VARCHAR(12),ERD.RemoteStartDate,101) ,'--'),
				@EndDate=ISNULL(CONVERT(VARCHAR(12),ERD.RemoteEndDate,101) ,'--')
             FROM EmploymentRemoteDetails ERD
                  INNER JOIN EmploymentOfferAcceptedTXN EOAT WITH (NOLOCK) ON ERD.EmploymentOATXNID = EOAT.EmploymentOATXNID
                  INNER JOIN OfferAcceptedTXN OAT WITH (NOLOCK) ON EOAT.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID
                  INNER JOIN MultipleSelection MS WITH (NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID
                  INNER JOIN Selection S WITH (NOLOCK) ON MS.SelectionID = S.SelectionID
                  INNER JOIN vw_CandidateBasicDetail CM WITH (NOLOCK) ON S.CandidateID = CM.CandidateID
                  INNER JOIN RequirementMaster RM WITH (NOLOCK) ON S.RequirementID = RM.RequirementID
                  LEFT OUTER JOIN RequirementUserTxn rut WITH (NOLOCK) ON rm.RequirementID = rut.RequirementID
                  LEFT OUTER JOIN UserMaster ACname WITH (NOLOCK) ON ACname.UserID = RUT.AccountManager
                  LEFT OUTER JOIN UserMaster TeamLead WITH (NOLOCK) ON RUT.TeamLead = TeamLead.UserID
                  INNER JOIN ClientMaster Client WITH (NOLOCK) ON RM.ClientID = Client.ClientID
             WHERE ERD.CompanyID = @CompanyID
                   AND ERD.EmployeeRemoteDetailsID = @EmploymentRemoteDetailsID;

		  
             -- GET User Details

             DECLARE @FromEmailID INT= 0;
             DECLARE @Ext VARCHAR(5)= NULL;
             DECLARE @CurrentUserEmail VARCHAR(255)= NULL;
             DECLARE @CurrentUserName VARCHAR(50)= '';
             DECLARE @LoginUserEmail VARCHAR(50)= '';
             SELECT @Ext = Extension,
                    @FromEmailID = FM.FromEmailID,
                    @CurrentUserEmail = FM.Email,
                    @CurrentUserName = UM.DisplayUserName,
                    @LoginUserEmail = um.UserEmail
             FROM UserMaster UM WITH (NOLOCK)
                  INNER JOIN UserCompanyTxn uct WITH (NOLOCK) ON uct.UserID = um.UserID
                  INNER JOIN FromEmailMaster FM WITH (NOLOCK) ON uct.FromEmailID = FM.FromEmailID
                                                                 AND FM.IsActive = 1
             WHERE UM.UserID = @UserID
                   AND uct.ClientAccountTypeID = @ClientAccountTypeID
                   AND UCT.CompanyID = @CompanyID;

             --REPLACE Emailbody
             SET @EmailSubject = 'COVID-19 Details FOR '+' '+@CandidateName;
             SELECT @EmailBody = ViewContent
             FROM ViewMaster WITH (NOLOCK)
             WHERE ViewPath = '/Views/MailTemplate/CovidDetails.cshtml'
                   AND CompanyID = @CompanyID;
             IF(@EmailBody IS NOT NULL)
                 BEGIN
                     DECLARE @EmailText VARCHAR(MAX);
                     SET @EmailText = @EmailBody;

                     DECLARE @EmailTo VARCHAR(1000)= NULL;
				 DECLARE @EmailCC VARCHAR(1000)= NULL;
                     SELECT @EmailTo = KeyValue
                     FROM AppConfig
                     WHERE KeyText = 'RCI.RemoteDetailsEmailTo'
                           AND CompanyID = @CompanyID;

				SELECT @EmailCC = KeyValue
                     FROM AppConfig
                     WHERE KeyText = 'RCI.RemoteDetailsEmailCC'
                           AND CompanyID = @CompanyID;

			   SET @Comment=(SELECT TOP 1 Comments FROM EmploymentRemoteDetailsComments ERDC WITH(NOLOCK) 
			   INNER JOIN EmploymentRemoteDetails ERD ON ERDC.EmploymentOATxnID = ERD.EmploymentOATXNID
			   where 
				ERD.EmployeeRemoteDetailsID = @EmploymentRemoteDetailsID 
				ORDER BY CreatedDate DESC)

                     SET @EmailText = REPLACE(@EmailText, '#SourceProsCanURL#', @SourceProsUrl+'/Candidate/Details/'+LTRIM(RTRIM(STR(@CandidateID))));
				 SET @EmailText = REPLACE(@EmailText, '#SourceProsReqURL#', @SourceProsUrl+'/Requirement/Details/'+LTRIM(RTRIM(STR(@RequirementID))));
                     SET @EmailText = REPLACE(@EmailText, '#CandidateName#',ISNULL(@CandidateName,''));
				  SET @EmailText = REPLACE(@EmailText, '#RequirementCode#',ISNULL(@RequirementCode,''))
                     SET @EmailText = REPLACE(@EmailText, '#Supplier#', ISNULL(@ClientName, ''));
				 SET @EmailText = REPLACE(@EmailText, '#WokrinfOffSiteOnsite#', CASE WHEN @IsRemote=1 THEN 'Working Off site/ Remote / WFH' ELSE 'Working On site / WFO' END);
                     SET @EmailText = REPLACE(@EmailText, '#Startdate#', @StartDate);
				 SET @EmailText = REPLACE(@EmailText, '#Enddate#', @EndDate);
				 SET @EmailText = REPLACE(@EmailText, '#Essentails#', CASE WHEN @IsEssential=1 THEN 'Essential' ELSE 'Non Essential' END);
				 SET @EmailText = REPLACE(@EmailText, '#OffSiteOnsite#', CASE WHEN @IsRequiredOffsiteOnsite=1 THEN 'Off site' ELSE 'On site' END);
				SET @EmailText = REPLACE(@EmailText, '#IsSymptoms#', CASE WHEN @IsSysmptomsVisible=1 THEN 'Yes' ELSE 'No' END);
				 SET @EmailText = REPLACE(@EmailText, '#Title#', ISNULL('COVID-19 Details FOR ', ''));
                     SET @EmailText = REPLACE(@EmailText, '#UserName#', ISNULL(@CurrentUserName, ''));
                     SET @EmailText = REPLACE(@EmailText, '#ExtNo#', ISNULL(@Ext, ''));
                     SET @EmailText = REPLACE(@EmailText, '#UserEmail#', ISNULL(@CurrentUserEmail, ''))
				 SET @EmailText = REPLACE(@EmailText, '#Comment#', ISNULL(@Comment, ''));
                     IF @AMEmail IS NOT NULL
                        OR @AMEmail <> ''
                         BEGIN
                             SET @EmailTo = @EmailTo+';'+@AMEmail;
                         END;
                     IF @TLMEmail IS NOT NULL
                        OR @TLMEmail <> ''
                         BEGIN
                             SET @EmailTo = @EmailTo+';'+@TLMEmail;
                         END;
                 END;
             DECLARE @ID INT= 0;
             EXEC Beta_usp_IU_EmailNotificationToUser
                  @EmailTo,
                  @CurrentUserEmail,
                  @EmailCC,
                  @EmailSubject,
                  @EmailText,
                  @FromEmailID,
                  @UserID,
                  @CompanyID,
                  @ID OUTPUT;
             SELECT @ID;
             SET NOCOUNT OFF;
         END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;
         END CATCH;
     END;

GO

