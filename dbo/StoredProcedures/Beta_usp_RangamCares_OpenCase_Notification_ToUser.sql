CREATE PROCEDURE [Beta_usp_RangamCares_OpenCase_Notification_ToUser]
-- =============================================
-- Author		: HARESH KYADA
-- Create date	: 04/21/2020
-- Description	: Email notificaton to rangam cares user after case open hours 36 and 48  
-- =============================================
AS
BEGIN
	BEGIN TRY
			DECLARE @FromEmailID INT=1
			,@CompanyID INT=1
		
		DECLARE @CurrentUserEmail VARCHAR(255)=NULL
		DECLARE @EmailBody VARCHAR(max)=NULL
		,@Table VARCHAR(max)=NULL
		SELECT @EmailBody = ViewContent
             FROM ViewMaster WITH (NOLOCK)
             WHERE ViewPath = '/Views/MailTemplate/RangamCaresCaseOpenNotification.cshtml'

		SELECT DISTINCT ISNULL(nullif(CONCAT(FirstName,' ',NULLIF(CONCAT(LastName,' '),' ')),''),CC.Email)AS CandidateName,
					CC.CandidateID,
					RM.RequirementID,
					CM.ClientName,
					RM.RequirementCode,
					JTM.JobTitleText,
					RSM.CaseStatusName,
					UM.DisplayUserName,
					um.UserEmail,
					Count(1)Over() as TotalCount,
					Comments = (SELECT STUFF((SELECT '--> Case ' + RSM.CaseStatusName + ' by ' + UM.DisplayUserName + ' on ' + Convert(varchar(20),CAST(RCDD.CreatedDate AS DATE)) + ' : ' + Comments 
								FROM RCCaseDetail RCDD WITH(NOLOCK)
								INNER JOIN RCCaseMaster RCM WITH(NOLOCK) ON RCM.CaseMasterID = RCDD.CaseMasterID
								INNER JOIN UserMaster UM WITH(NOLOCK) ON UM.UserID = RCDD.CreatedBy
								INNER JOIN RCCaseStatusMaster RSM WITH(NOLOCK) ON RSM.CaseStatusID = RCDD.CaseStatusID
								WHERE RCDD.CaseMasterID = RCD.CaseMasterID
								ORDER BY RCDD.CasDetailID ASC
								FOR XML PATH(''), TYPE).value('.', 'VARCHAR(MAX)'), 1, 0, SPACE(0))),

					CaseOpenDate=convert(varchar(20),caseopen.CreatedDate,101),
					CaseOpenHours=str(DATEDIFF(hour,caseopen.CreatedDate,GETDATE()))
					,CaseOpenHoursFlg=CASE WHEN DATEDIFF(hour,caseopen.CreatedDate,GETDATE())>=48 THEN 3 
						WHEN DATEDIFF(hour,caseopen.CreatedDate,GETDATE()) >=36 THEN 2 
						WHEN DATEDIFF(hour,caseopen.CreatedDate,GETDATE())>=24 THEN 1 
						ELSE 4
						END,

						RCD.CasDetailID
					into #tmp FROM  RCCaseDetail RCD WITH(NOLOCK)
					INNER JOIN RCCaseMaster RCM WITH(NOLOCK) ON RCM.CaseMasterID = RCD.CaseMasterID AND RCM.CurrentCaseStatusID = RCD.CaseStatusID
					INNER JOIN RCCaseStatusMaster RSM WITH(NOLOCK) ON RSM.CaseStatusID = RCM.CurrentCaseStatusID
					LEFT JOIN EmploymentOfferAcceptedTXN EOATXN WITH (NOLOCK) on EOATXN.EmploymentOATXNID = RCM.EmploymentOATXNID
					INNER JOIN OfferAcceptedTXN OAT WITH(NOLOCK) ON EOATXN.OfferAcceptedTXNID=OAT.OfferAcceptedTXNID
					INNER JOIN OfferAcceptedMaster OAM WITH(NOLOCK) ON OAM.OfferAcceptedID=OAT.OfferAcceptedID
					INNER JOIn MultipleSelection MS WITH(NOLOCK)		on MS.MultipleSelectionID=OAT.MultipleSelectionID
					INNER JOIN Selection S WITH(NOLOCK)					on S.SelectionID=MS.SelectionID
					INNER JOIN CandidateMaster CC WITH(NOLOCK)			on CC.CandidateID=S.CandidateID
					INNER JOIN RequirementMaster RM WITH(NOLOCK)		on RM.RequirementID=S.RequirementID
					INNER JOIN JobTitleMaster JTM WITH(NOLOCK)			on JTM.JobTitleID=RM.JobTitleID
					INNER JOIN ClientMaster CM WITH(NOLOCK)				on CM.ClientID=RM.ClientID
					LEFT JOIN Employment E WITH (NOLOCK) on EOATXN.EmploymentOATXNID = E.EmploymentOATXNID
					Left Join UserMaster UM WITH (NOLOCK) on UM.UserID = RCM.RCTeamMemberID
					LEFT JOIN (
						SELECT Row_number() over( partition by rcdd.CaseMasterID order by rcdd.CreatedDate desc )rownum,
						rcdd.CreatedDate,rcdd.CaseMasterID FROM RCCaseDetail RCDD WITH(NOLOCK)
								INNER JOIN RCCaseMaster RCM WITH(NOLOCK) ON RCM.CaseMasterID = RCDD.CaseMasterID
								INNER JOIN UserMaster UM WITH(NOLOCK) ON UM.UserID = RCDD.CreatedBy
								INNER JOIN RCCaseStatusMaster RSM WITH(NOLOCK) ON RSM.CaseStatusID = RCDD.CaseStatusID
								WHERE  RCDD.CaseStatusID=1
								) caseopen on caseopen.CaseMasterID = RCD.CaseMasterID and caseopen.rownum=1
					
					
					WHERE RCD.CompanyID=@CompanyID 
						AND RCD.CaseStatusID <> 5						
					ORDER BY CaseOpenDate DESC	



					SELECT ROW_NUMBER() OVER(ORDER BY RCD.CasDetailID ASC) AS RowNum,RCD.* 
					INTO #final 
					FROM #tmp RCD
					LEFT JOIN RangamCaresNotificationAttempt RCNE WITH(NOLOCK) 
						ON RCNE.CasDetailID=RCD.CasDetailID												
					WHERE  RCNE.CasDetailID IS NULL AND rcd.CaseOpenHoursFlg>1

					DECLARE @Subject VARCHAR(50)= NULL
					,@EmailBCC  VARCHAR(200)=NULL

					
					SELECT @EmailBCC=KEYValue FROM AppConfig WHERE KeyText='RangamCares.CaseOpen.EmailBCC'
						AND CompanyID=@CompanyID

					DECLARE @MIN INT ,@MAX INT
					SELECT @MIN=Min(RowNum),@MAX=MAX(RowNum) from #final
					
					WHILE(@MIN<=@MAX)
						BEGIN
							DECLARE @CaseOpenHoursFlg INT 
							DECLARE @EmailText VARCHAR(MAX)							
							DECLARE @EmailTo VARCHAR(200)
								,@EmailCC  VARCHAR(200)
								
							DECLARE @CasDetailID INT=0
							SELECT @CaseOpenHoursFlg=CaseOpenHoursFlg,@EmailTo=UserEmail,@CasDetailID=CasDetailID from #final where RowNum=@MIN
							
							
							SET @EmailText=@EmailBody

							SET @Subject = 'Rangam cares case open';
							SELECT @EmailText=
								REPLACE(
									REPLACE(
										REPLACE(
											REPLACE(
												REPLACE(
													REPLACE(								
														REPLACE(@EmailText,'#CandidateName#',ISNULL(CandidateName,''))
													,'#ReqCode#',ISNULL(RequirementCode,''))
												,'#ClientName#',ISNULL(ClientName,''))
											,'#UserName#',ISNULL(DisplayUserName,''))
										,'#CaseOpenDate#',ISNULL(CaseOpenDate,''))
									,'#TotalHours#',ISNULL(CaseOpenHours,''))
								,'#Comments#',ISNULL(Comments,''))
							FROM #final WHERE RowNum=@MIN
							
							IF @CaseOpenHoursFlg=3
								BEGIN
									SET @EmailCC=@EmailTo;
									SELECT @EmailTo=KeyValue from AppConfig WITH(NOLOCK) 									
										WHERE KeyText='RangamCares.CaseOpen.EmailTo' AND CompanyID=@CompanyID										
								END	
							ELSE
								BEGIN
									SELECT @EmailCC=KeyValue from AppConfig WITH(NOLOCK) 									
										WHERE KeyText='RangamCares.CaseOpen.EmailCC' AND CompanyID=@CompanyID
								END						
							DECLARE @EID INT=0
							EXEC Beta_usp_IU_EmailNotificationToUser  
								@EmailTo,
								@EmailBCC,
								@EmailCC,
								@Subject,
								@EmailText,
								@FromEmailID,
								55,
								@CompanyID
								,@EID OUTPUT
							IF NOT EXISTS(SELECT 1 FROM RangamCaresNotificationAttempt WITH(NOLOCK) WHERE CasDetailID=@CasDetailID)
								BEGIN
									INSERT INTO RangamCaresNotificationAttempt(CasDetailID,MailAttempt)
									SELECT @CasDetailID,@CaseOpenHoursFlg
								END
							ELSE
								BEGIN
									UPDATE RangamCaresNotificationAttempt SET MailAttempt=@CaseOpenHoursFlg
									WHERE CasDetailID=@CasDetailID
								END
						SET @MIN=@MIN+1
					END
					drop table #final
					drop table #tmp
					
	END TRY       
		BEGIN CATCH
			EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

