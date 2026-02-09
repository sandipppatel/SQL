

CREATE PROCEDURE [Beta_usp_Get_CRA_Notification_ToCandidate] 
/*
Author		: HARESH KYADA
Created On	: 11/16/2018
Description	: Selection for Interview Schedule Notification Details...............
Parameters	: EXEC  [dbo].[Beta_usp_Get_CRA_Notification_ToCandidate] 

--Update History :-
------------------------------------------------------------------------------------------------------
--SrNo. UpdatedDate           UpdatedBy            Description
--1.    29-SEPT-2023		  Shailesh Desai       Added Condition For Abbort Client add EST in timeZone and Replace Client Job By Requirement Code When Send Email. CAB ID 9733
--2.	27-Mar-2024			  Sweta Rana		   Added ClientID 351-JNJ(Canada) To display Client Job code in CRA email
--3.    1-oct-2024            Drashti patel		   Removed ClientID: 368 from line no:60 to get original Client code (without PWR)
----------------------------------------------------------------------------------------------------				
*/
@SelectionID INT = 0
,@ConfirmedDOB VARCHAR(10)=NULL	
,@CompanyID TINYINT=0		
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON


		DECLARE @EmailBody VARCHAR(MAX)=NULL
		DECLARE @EmailSubject VARCHAR(200)=NULL
		DECLARE @FromEmailID INT=0
		
		DECLARE @CandidateName VARCHAR(150)=NULL
		DECLARE @LastName VARCHAR(150)=NULL
		DECLARE @CandidateEmail VARCHAR(255)=NULL
		DECLARE @CandidateBirthDate VARCHAR(20)=NULL

		DECLARE @RequirementCode VARCHAR(100)=NULL
		DECLARE @RequirementJobTitle VARCHAR(150)=NULL
		
		DECLARE @ClientName VARCHAR(250)=NULL
		DECLARE @TLMEmail VARCHAR(255)=NULL
		DECLARE @AMEmail VARCHAR(255)=NULL
		DECLARE @ClientAccount VARCHAR(50)=NULL
		DECLARE @RequirementID INT=0,@ClientID INT=0
		DECLARE @CandidateID INT=0		
		DECLARE @TREmail VARCHAR(1500)=NULL
		DECLARE @SDMEmail VARCHAR(1500)=NULL

		SELECT  @CandidateID=s.CandidateID
			,@CandidateName=CONCAT( FirstName,' ', ISNULL(LastName,' ')) 
			,@LastName=ISNULL(CM.LastName,'')
			,@CandidateEmail=cm.Email
			,@CandidateBirthDate=ISNULL(FORMAT(CM.Birthdate, 'MM/dd'),'')
			,@RequirementCode=CASE WHEN CLM.ClientID in(106,227) THEN --106,227 SET LIVE --368
				CASE WHEN RM.ClientJobCode IS NOT NULL OR RM.ClientJobCode<>'' THEN 'PWR'+ISNULL(RM.ClientJobCode,'') 
					ELSE 
						RM.RequirementCode 
					END			
				WHEN CLM.ClientID IN (39,217,270,345,191,190,351,368) THEN  
					ISNULL(RM.ClientJobCode,RM.RequirementCode)
				ELSE
					RM.RequirementCode
				END	
			,@RequirementJobTitle=ISNULL(jtlm.JobTitleText ,'--')			
			,@SelectionID=S.SelectionID
			,@RequirementID=RM.RequirementID
			,@ClientID=RM.ClientID
			,@ClientName=CASE WHEN CLM.ClientID=220 -- 227 SET LIVE
				 THEN 'Pfizer' ELSE clm.ClientName END
			,@AMEmail=AccountManager.UserEmail
			,@TLMEmail=FEM.Email
			,@SDMEmail=SDMuser.UserEmail
			,@ClientAccount=CAT.ClientAccountName
			,@FromEmailID=FM.FromEmailID
			,@TREmail = (SELECT STUFF((			
				Select ';'+ FEM.Email from RequirementAssignTxn RAT WITH(NOLOCK)
				LEFT JOIN UserMaster TR WITH(NOLOCK) ON RAT.UserID=TR.UserID
				LEFT JOIN UserCompanyTxn UCT WITH(NOLOCK) ON UCT.UserID=TR.UserID
				   AND UCT.ClientAccountTypeID=Clm.ClientAccountTypeID
				LEFT JOIN FromEmailMaster FEM WITH(NOLOCK) ON FEM.FromEmailID=UCT.FromEmailID			   
				LEFT JOIN ClientAccountType CAT WITH(NOLOCK) ON CAT.ClientAccountTypeID=CLM.ClientAccountTypeID
				WHERE rat.RequirementID=s.RequirementID and rat.IsRequirementAssignedActive=1 and tr.IsActive=1
				FOR XML PATH('')
				),1,1,''))
	FROM Selection S  WITH (NOLOCK) 
		INNER JOIN CandidateMaster CM WITH (NOLOCK) ON CM.CandidateID=S.CandidateID
		INNER JOIN RequirementMaster  RM WITH (NOLOCK) ON RM.RequirementID=S.RequirementID
		INNER JOIN ClientMaster CLM WITH (NOLOCK) ON CLM.ClientID = RM.ClientID							
		LEFT OUTER JOIN JobTitleMaster jtlm WITH(NOLOCK) ON jtlm.JobTitleID=rm.JobTitleID		
		LEFT JOIN RequirementUserTxn RMUSER WITH(NOLOCK) ON RMUSER.RequirementID=rm.RequirementID
		LEFT JOIN UserMaster TeamLead WITH(NOLOCK) ON RMUSER.TeamLead=TeamLead.UserID
		LEFT JOIN UserMaster SDMuser WITH(NOLOCK) ON SDMuser.UserID=RMUSER.SDMID
		LEFT JOIN UserCompanyTxn UCT WITH(NOLOCK) ON UCT.UserID=TeamLead.UserID
			AND UCT.ClientAccountTypeID=Clm.ClientAccountTypeID
		LEFT JOIN FromEmailMaster FEM WITH(NOLOCK) ON FEM.FromEmailID=UCT.FromEmailID
		LEFT JOIN UserMaster AccountManager WITH(NOLOCK) ON RMUSER.AccountManager=AccountManager.UserID
		LEFT JOIN ClientAccountType CAT WITH(NOLOCK) ON CAT.ClientAccountTypeID=CLM.ClientAccountTypeID
		LEFT JOIN (SELECT FEM.ClientAccountTypeID, FEM.FromEmailID,FEM.Email FROM FromEmailMaster FEM WITH(NOLOCK) WHERE FromEmailID IN(1,17,339)
			) FM on FM.ClientAccountTypeID=CLM.ClientAccountTypeID
		WHERE s.SelectionID=@SelectionID			
		AND S.CompanyID=@CompanyID

		--Get Email Body text
		IF @ClientID IN(106,227) --PFIZER,PFIZER(RCI) --106,227 SET LIVE 
			BEGIN
				SET @EmailSubject='Pfizer RTR-' +ISNULL(@RequirementCode,'')+' '+@CandidateName
				SELECT @EmailBody=ViewContent FROM ViewMaster WITH(NOLOCK) 
				WHERE ViewPath='/Views/MailTemplate/RightToRepresentPfizer.cshtml'
					AND CompanyID=@CompanyID					
			END
		ELSE IF @ClientID=217 --Motorola Solutions Inc 
			BEGIN
				SET @EmailSubject=ISNULL(@RequirementCode,'')+' '+@LastName + '-CANDIDATE REPRESENTATION AGREEMENT FORM'
				SELECT @EmailBody=ViewContent FROM ViewMaster WITH(NOLOCK) 
				WHERE ViewPath='/Views/MailTemplate/RightToRepresentMotorolaSolutionsInc.cshtml'
					AND CompanyID=@CompanyID					
			END
		ELSE IF @ClientID=270 --Intel 
			BEGIN
				SET @EmailSubject=ISNULL(@RequirementCode,'')+' '+@LastName + '-CANDIDATE REPRESENTATION AGREEMENT FORM'
				SELECT @EmailBody=ViewContent FROM ViewMaster WITH(NOLOCK) 
				WHERE ViewPath='/Views/MailTemplate/RightToRepresentIntel.cshtml'
					AND CompanyID=@CompanyID					
			END
		ELSE IF @ClientID=345 --John Deere
			BEGIN
				SET @EmailSubject=ISNULL(@RequirementCode,'')+' '+@LastName + '-CANDIDATE REPRESENTATION AGREEMENT FORM'
				SELECT @EmailBody=ViewContent FROM ViewMaster WITH(NOLOCK) 
				WHERE ViewPath='/Views/MailTemplate/RightToRepresentjohndeere.cshtml'
					AND CompanyID=@CompanyID					
			END
		ELSE IF @ClientID=191 --Abbvie
			BEGIN
				SET @EmailSubject=ISNULL(@RequirementCode,'')+' '+@LastName + '-CANDIDATE REPRESENTATION AGREEMENT FORM'
				SELECT @EmailBody=ViewContent FROM ViewMaster WITH(NOLOCK) 
				WHERE ViewPath='/Views/MailTemplate/RightToRepresentabbvie.cshtml'
					AND CompanyID=@CompanyID					
			END
		ELSE --rest of all client
			BEGIN
				SET @EmailSubject=ISNULL(@RequirementCode,'')+' '+@RequirementJobTitle + ' '+@CandidateName +'-CANDIDATE REPRESENTATION AGREEMENT FORM'
				SELECT @EmailBody=ViewContent FROM ViewMaster WITH(NOLOCK) 
				WHERE ViewPath='/Views/MailTemplate/RightToRepresent.cshtml'
					AND CompanyID=@CompanyID					
			END
			
		IF(@EmailBody IS NOT NULL )
			BEGIN
				DECLARE @DateTimeNow VARCHAR(40)=ISNULL(FORMAT(GetDate(), 'MM/dd/yyyy hh:mm tt'),'')
				DECLARE @EmailText VARCHAR(MAX)
				SET @EmailText=@EmailBody
				
				SET @EmailText=REPLACE(@EmailText,'#ConfirmedDOB#',ISNULL(@ConfirmedDOB,''))
				SET @EmailText=REPLACE(@EmailText,'#CandidateName#',ISNULL(@CandidateName,''))
				SET @EmailText=REPLACE(@EmailText,'#CandidateEmail#',ISNULL(@CandidateEmail,''))
				SET @EmailText=REPLACE(@EmailText,'#BirthDate#',ISNULL(@CandidateBirthDate,''))

				SET @EmailText=REPLACE(@EmailText,'#RequirementID#',ISNULL(RTRIM(LTRIM(STR(@RequirementID))),''))
				SET @EmailText=REPLACE(@EmailText,'#RequirementCode#',ISNULL(@RequirementCode,''))
				SET @EmailText=REPLACE(@EmailText,'#ClientJobCode#',ISNULL(@RequirementCode,''))
				SET @EmailText=REPLACE(@EmailText,'#ClientName#',ISNULL(@ClientName,''))
				SET @EmailText=REPLACE(@EmailText,'#ClientAccount#',ISNULL(@ClientAccount,''))
				SET @EmailText=REPLACE(@EmailText,'#JobTitleText#',ISNULL(@RequirementJobTitle,''))
				
				IF(@ClientID = 190) -- Condition Added for Print EST in time On 29 SEPT 2023 By Shailesh Desai
					BEGIN
						SET @EmailText=REPLACE(@EmailText,'#DateTimeNow#',ISNULL(Concat(@DateTimeNow,' EST'),''))
					END
				ELSE
					BEGIN
						SET @EmailText=REPLACE(@EmailText,'#DateTimeNow#',ISNULL(@DateTimeNow,''))
					END
				
				IF @TLMEmail IS NOT NULL AND @TLMEmail<>''
					BEGIN 
						IF LEN(@SDMEmail)>0
							BEGIN
								SET @TLMEmail=@TLMEmail+';' +ISNULL(@AMEmail,'')+';'+@SDMEmail
							END
						ELSE
							BEGIN
								SET @TLMEmail=@TLMEmail+';' +ISNULL(@AMEmail,'')
							END
					END
				ELSE
					BEGIN
						IF LEN(@SDMEmail)>0
							BEGIN
								SET @TLMEmail=ISNULL(@AMEmail,'s.p@rangam.com')+';'+@SDMEmail
							END
						ELSE
							BEGIN
								SET @TLMEmail=ISNULL(@AMEmail,'s.p@rangam.com')
							END
					END
				IF @TREmail <> '' AND @TREmail IS NOT NULL
				    BEGIN
					   SET @TLMEmail = @TLMEmail + ';' + @TREmail
				    END


				DECLARE @ClientEmail Varchar(255) = ''
				IF EXISTS(Select 1 from RequirementMaster  WITH(NOLOCK) Where Clientid in (39, 218) and RequirementID = @RequirementID)
				BEGIN
					Select @ClientEmail = KeyValue from AppConfig WITH(NOLOCK) WHERE KeyText = 'RTRSpecificClientEmail'
					 
					
					SELECT CandidateID = @CandidateID
					,RequirementID = @RequirementID
					,EmailSubject = @EmailSubject
					,EmailBody = @EmailText
					,EmailTo  =  @ClientEmail
					,CCTo =   CONCAT(ISNULL(@CandidateEmail,'') , ';' , ISNULL(@TLMEmail,''))
					,EmailSentTypeID = 6 --Confirmation Email to candidate				
					,FromEmailID=@FromEmailID


				END
				ELSE
				BEGIN

					SELECT CandidateID = @CandidateID
					,RequirementID = @RequirementID
					,EmailSubject = @EmailSubject
					,EmailBody = @EmailText
					,EmailTo  =  @TLMEmail
					,CCTo = @CandidateEmail
					,EmailSentTypeID=6 --Confirmation Email to candidate				
					,FromEmailID=@FromEmailID
				END		
			END		
			
		SET NOCOUNT OFF
	END TRY

	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

