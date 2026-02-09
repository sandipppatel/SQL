CREATE PROCEDURE [dbo].[Beta_usp_SendSurveyForRangamCares_Notification_ToCandidate] 
--	Author		: Sweta Rana
--	CreatedOn	: 11-9-2019
--	Description	: Rangam Cares survey Request all details with email template...............				
--	Parameters	: EXEC  [dbo].[Beta_usp_SendSurveyForRangamCares_Notification_ToCandidate] 

/*----------------------------------------------------------------------------------------------------
Update History :-
----------------------------------------------------------------------------------------------------
SrNo.			UpdatedDate						UpdatedBy                   Description
1.				29 Jan 2024						Ravisha						Add @SelectionID to pass in URL
----------------------------------------------------------------------------------------------------*/
									

AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON

--==============USER INFORMATION ===========================		
		DECLARE @EmailBody VARCHAR(max)=NULL
		DECLARE @EmailSubject VARCHAR(200)=NULL
		DECLARE @CompanyID INT=1
		DECLARE @CandidateEmail VARCHAR(255)=NULL
		DECLARE @SourceProsUrl VARCHAR(1000)=NULL
		DECLARE @URL VARCHAR(1000)=NULL
		
IF OBJECT_ID('tempdb..#tblCandidate') IS NOT NULL
                 BEGIN
                     DROP TABLE #tblCandidate;
                 END;
---------GET URL---------------

		SELECT @SourceProsUrl=KeyValue
					FROM AppConfig
					 WHERE CompanyID = 1
							  AND KeyText = 'SiteURL';
------------------------------------------------------------------

--------------30 Days Data----------------------------------------
		DECLARE @minCan INT
        DECLARE @maxCan INT
		;WITH CTE AS (
		SELECT 
			CC.CandidateID,
			CC.Email,
			ISNULL(nullif(CONCAT(FirstName,' ',NULLIF(CONCAT(LastName,' '),' ')),''),cm.Email)AS CandidateName,	
			RangamCaresUserName=	RangamCaresUser.DisplayUserName,
			RCTeamMemberID=ISNULL(RCMember.RCTeamMemberID,CH.RangamCareID)	, 
			RM.RequirementCode,
			RM.RequirementID ,
			OAM.OfferAcceptedID,
			E.EmploymentOATxnID,
			RCC.CaseMasterID,
			S.SelectionID
		FROM OfferAcceptedMaster OAM WITH(NOLOCK)	
			INNER JOIN OfferAcceptedTXN OAT WITH(NOLOCK)				ON OAM.OfferAcceptedID=OAT.OfferAcceptedID
			INNER JOIN MultipleSelection MS WITH(NOLOCK)				ON MS.MultipleSelectionID=OAT.MultipleSelectionID
			INNER JOIN Selection S WITH(NOLOCK)							ON S.SelectionID=MS.SelectionID
			INNER JOIN RequirementMaster RM WITH(NOLOCK)				ON RM.RequirementID=S.RequirementID							
			INNER JOIN ClientMaster CM WITH(NOLOCK)						ON CM.ClientID=RM.ClientID										
			INNER JOIN CandidateMaster CC WITH(NOLOCK)					ON CC.CandidateID=S.CandidateID
			left join CandidatePortal CP WITH(NOLOCK) ON CP.CandidateID = CC.CandidateID
			INNER JOIN SingleSelection SS WITH(NOLOCK)					ON SS.SelectionID=S.SelectionID			
			INNER JOIN EmploymentOfferAcceptedTXN EOATXN WITH (NOLOCK)	ON EOATXN.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID
			LEFT OUTER JOIN Employment E WITH (NOLOCK)					ON EOATXN.EmploymentOATXNID = E.EmploymentOATXNID			
			LEFT OUTER JOIN EmploymentProjectStatusDetail EPSD WITH (NOLOCK) ON EPSD.EmploymentOATXNID = EOATXN.EmploymentOATXNID
			LEFT OUTER JOIN EmploymentProjectStatusMaster EPSM WITH (NOLOCK) ON EPSD.EmploymentProjectStatusMasterID = EPSM.EmploymentProjectStatusMasterID							
			Left JOIN ClientHolding CH WITH (NOLOCK) ON CH.ClientID = RM.ClientID
			Left JOIN UserMaster RangamCaresUser WITH (NOLOCK) ON CH.RangamCareID= RangamCaresUser.UserID
			Left JOIN RCCaseMaster RCC WITH (NOLOCK) ON E.EmploymentOATXNID= RCC.EmploymentOATXNID
			LEFT OUTER JOIN (
					SELECT EmploymentOATXNID,EmploymentExpectedEndDate,
					RANK() OVER (PARTITION BY EmploymentOATXNID ORDER BY ModifiedDate desc) destrank
					FROM EmploymentEnd 				
					) a ON a.EmploymentOATXNID = EOATXN.EmploymentOATXNID AND destrank=1
			LEFT JOIN (SELECT MAX(RCTeamMemberID) as RCTeamMemberID,EmploymentOATXNID FROM RCCaseMaster WITH(NOLOCK)
		GROUP BY EmploymentOATXNID
		)RCMember ON RCMember.EmploymentOATXNID=EOATXN.EmploymentOATXNID
		WHERE --(DATEDIFF(Day, E.EmploymentStartDate, GetDate()) = 30 AND 
			E.EmploymentStartDate BETWEEN DATEADD(DAY,-30,GETDATE()) and  GETDATE()
				AND OAM.HiringStatusID = 2 
				AND EPSM.EmploymentProjectStatusMasterID  IN (1,10,11)
				--AND SS.ActionID =  7 								
				--AND Ms.ActionTaken = 7
				--AND CM.ClientID <> 110
				AND CM.ClientAccountTypeID = 1
				
		ORDER BY E.EmploymentStartDate OFFSET 0 ROWS)

		SELECT * 
		,ROW_NUMBER() over (order by CandidateID) as rowid 
		INTO #tblCandidate
		FROM CTE
--------------------------------------------------------------------------------------------------------------------

			SELECT @minCan = 1, @maxCan = COUNT(rowid)
             FROM #tblCandidate
             WHILE (@maxCan >= @minCan)
                   BEGIN
								DECLARE @CandidateID INT=0,@CandidateEmailto Varchar(200), @CandidateName VARCHAR(150)=NULL,@EID INT=0,@OfferAcceptedID INT=0,@EmploymentOATxnID INT=0,@CaseMasterID INT=0
								DECLARE @RCITeamMemberID INT,@RequirementCode Varchar(200),@RequirementID INT=0,@EmailCC Varchar(200)='',@Emailto Varchar(200);
								DECLARE @SelectionID INT

								SELECT @CandidateID = CandidateID,@CandidateEmailto = Email ,@CandidateName = CandidateName ,
								@RCITeamMemberID=RCTeamMemberID,@RequirementCode=RequirementCode,@RequirementID=RequirementID,
								@OfferAcceptedID=OfferAcceptedID,
								@EmploymentOATxnID=EmploymentOATxnID,
								@CaseMasterID=CaseMasterID,
								@SelectionID = SelectionID
                                FROM #tblCandidate
                                WHERE rowId = @maxCan

							IF(@CandidateID <> 0)
								BEGIN
									IF(@RCITeamMemberID=0 OR @RCITeamMemberID IS NULL) -- When no rangam cares team member assigned
										BEGIN

										--When Rangam Cares Team Member Not assigned to candidate
										SELECT @EmailBody=ViewContent
										FROM ViewMaster WITH(NOLOCK) 
										WHERE ViewPath='/Views/MailTemplate/RangamCaresTeamMemberAssignmentAutoMail.cshtml'

									--Send Email to Mandy (TL) Rangam Cares 
									IF(@EmailBody IS NOT NULL)
													 BEGIN
										
														SET @EmailSubject =  'Assign RangamCares team member to '+@CandidateName +'on ' +@RequirementCode
														 SET @EmailBody = REPLACE(@EmailBody, '#CandidateURL#', @SourceProsUrl+'/Candidate/Details/'+LTRIM(RTRIM(STR(@CandidateID))));
														 SET @EmailBody = REPLACE(@EmailBody, '#RequirementURL#', @SourceProsUrl+'/Requirement/Details/'+LTRIM(RTRIM(STR(@RequirementID))));
														 SET @EmailBody = REPLACE(@EmailBody, '#CandidateName#', ISNULL(@CandidateName, ''));
														 SET @EmailBody = REPLACE(@EmailBody, '#HiredConsultantListingUrl#', @SourceProsUrl+'/HumanResource/Consultants');						 
														 SET @EmailBody = REPLACE(@EmailBody, '#JobCode#', @RequirementCode);
														 SET @EmailCC=(SELECT KeyValue FROM AppConfig WITH(NOLOCK) WHERE KeyText like 'RangamCares.AssignTeamMember.EmailCC')
														 SET @EmailTO=(SELECT KeyValue FROM AppConfig WITH(NOLOCK) WHERE KeyText like 'RangamCares.AssignTeamMember.EmailTo')

														 EXEC Beta_usp_IU_EmailNotificationToUser
															  @EmailTo,
															  NULL,
															   @EmailCC,
															  @EmailSubject,
															  @EmailBody,
															  1,
															  55,
															  @CompanyID,
															  @EID OUTPUT;
														END;
												END
								--END
								ELSE
									BEGIN
										DECLARE @FromEmailID INT=0
										DECLARE @Ext VARCHAR(5)=NULL
										DECLARE @CurrentUserEmail VARCHAR(255)=NULL
										DECLARE @CurrentUserName VARCHAR(50)=''
										DECLARE @LoginUserEmail VARCHAR(50)=''
										DECLARE @UserCellNo VARCHAR(20)=NULL
										DECLARE @UserWorkPhone VARCHAR(20)=NULL

											SELECT @EmailBody=ViewContent
											FROM ViewMaster WITH(NOLOCK) 
											WHERE ViewPath='/Views/MailTemplate/SurveyForRangamCaresTeam.cshtml'

											DECLARE @ActionName VARCHAR(50)='Acknowledge/RangamCaresSurveyAfterOrientation?sp=';

											DECLARE @qs VARCHAR(500)=NULL,@encoded VARCHAR(500)=NULL
											SET @qs='id='+ LTRIM(RTRIM(STR(@CandidateID)))
											SET @qs=@qs+'&RCITeamMemberID='+LTRIM(RTRIM(STR(@RCITeamMemberID)))
											SET @qs=@qs+'&sentDate='+ LTRIM(RTRIM(CONVERT(varchar,GETDATE(),101)))
											SET @qs=@qs+'&SID='+LTRIM(RTRIM(STR(@SelectionID)))

											--SELECT @encoded=dbo.UrlEncode([dbo].[Encrypt](@qs,'rangam','sarkar', 'SHA1', 2,'OFRna73m*aze01xY',256))
											SELECT @encoded=[dbo].[AESEncrypt](@qs)		
											SET @URL=@SourceProsUrl+'/'+@ActionName+@encoded
											PRINT(@CaseMasterID)
											PRINT(@URL)

													SELECT 
														@Ext=Extension
														,@FromEmailID=FM.FromEmailID
														,@CurrentUserEmail=FM.Email
														,@CurrentUserName=UM.DisplayUserName 
														,@LoginUserEmail=um.UserEmail
														,@UserCellNo=um.CellPhone
														,@UserWorkPhone=um.WorkPhone
														FROM UserMaster UM WITH(NOLOCK)
														INNER JOIN UserCompanyTxn uct WITH(NOLOCK)
															ON uct.UserID=um.UserID 
														INNER JOIN FromEmailMaster FM WITH(NOLOCK)
															ON uct.FromEmailID=FM.FromEmailID AND FM.IsActive=1				
														WHERE UM.UserID=@RCITeamMemberID
															AND uct.ClientAccountTypeID=1
															AND UCT.CompanyID=1

											IF(@EmailBody IS NOT NULL)
												BEGIN
													SET @EmailSubject =  'Rangam Cares Survey After Orientation Process'
													SET @EmailBody = REPLACE(@EmailBody, '#CandidateName#', ISNULL(@CandidateName, ''));
													SET @EmailBody = REPLACE(@EmailBody, '#OnBoardSurveyUrl#', ISNULL(@URL,''))
													SET @EmailBody=REPLACE(@EmailBody,'#UserDirectPhone#',CASE WHEN @UserWorkPhone IS NOT NULL AND @UserWorkPhone<>'908-704-8843' THEN '<b>Direct Phone :</b>'+@UserWorkPhone ELSE '' END)
													SET @EmailBody=REPLACE(@EmailBody,'#UserName#',ISNULL(@CurrentUserName,''))
													SET @EmailBody=REPLACE(@EmailBody,'#ExtNo#','Ext:'+ ISNULL(@Ext,''))
													SET @EmailBody=REPLACE(@EmailBody,'#UserEmail#',ISNULL(@CurrentUserEmail,''))

													IF NOT EXISTS(SELECT 1 FROM RangamCaresSurveyAfterOrientationTxn Where OfferAcceptedID=@OfferAcceptedID)
														BEGIN

														CREATE TABLE #TempCandidateTable (EmailToCandidateID INT)
														DECLARE @EmailToCandidateID INT=0

														INSERT  INTO #TempCandidateTable
													 
														  EXEC [dbo].[Beta_usp_IU_EmailToCandidate]
														  @FromEmailID = @FromEmailID,
														  @EmailTo = @CandidateEmailto,
														  @EmailSubject = @EmailSubject,
														  @EmailBody = @EmailBody,
														  @EmailSentTypeID = 12,
														  @CandidateID = @CandidateID,
														  @RequirementID = @RequirementID,
														  @UserID = @RCITeamMemberID,
														  @EmailReceiveFromSvcID = 0,
														  @EmailStatusID = 0,
														  @IsInstantMail = 0,
														  @CompanyID = @CompanyID;
														 
														 --SELECT * from #TempCandidateTable

														SET  @EmailToCandidateID = (SELECT TOP 1 EmailToCandidateID FROM #TempCandidateTable)
														  
														  INSERT INTO RangamCaresSurveyAfterOrientationTxn
														  (OfferAcceptedID,EmailToCandidateID,MailAttempt,CompanyID)
														  Values(@OfferAcceptedID,@EmailToCandidateID,1,@CompanyID)

														  DROP Table #TempCandidateTable

														 END
													ELSE
														Update RangamCaresSurveyAfterOrientationTxn Set MailAttempt = MailAttempt+1 Where OfferAcceptedID=@OfferAcceptedID


												END

										END
										
						
							END;
							SET @CandidateID = 0;
							SET @maxCan = @maxCan - 1 ;
						END;
							                                    
		SET NOCOUNT OFF
END TRY       
	BEGIN CATCH
			EXEC uspErrorHandling
	END CATCH;
END

GO

