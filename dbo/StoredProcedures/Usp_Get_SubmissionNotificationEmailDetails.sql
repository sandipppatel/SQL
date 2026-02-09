CREATE PROCEDURE [Usp_Get_SubmissionNotificationEmailDetails] 
/*
Author		: HARESH KYADA
Created On	: 1/01/2016
Description	: Selection for Submission Notification Details...............
Parameters	: EXEC  [dbo].[Usp_Get_SubmissionNotificationEmailDetails] 5413740			
					
*/
	@SelectionID INT = 0
	,@FromEmailID int=0
	,@UserID int=0
	,@EmailBody varchar(max)=null
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON

		declare @UserEmail varchar(2000)=null
		declare @CandidateName varchar(150)=null
		declare @RequirementCode varchar(50)=null
		declare @RequirementJobTitle varchar(150)=null
		declare @RequirementJobType varchar(150)=null
		declare @RequirementContractType varchar(150)=null
		declare @RequirementDuration varchar(100)=null

		declare @RDCreatedDate varchar(12)=null
		declare @RequirementOpenDate varchar(12)=null
		declare @RequirementAddress varchar(150)=null
		
		declare @SubmissionBillRate varchar(15)=null
		declare @SubmissionPayRate varchar(15)=null
		declare @SubmissionPRTypeText varchar(15)=null
		declare @RequirementID int=0
		declare @CandidateID INT=0
	Select  @CandidateID=s.CandidateID
			,@CandidateName=nullif(CONCAT(FirstName,' ',NULLIF(CONCAT(LastName,' '),' ')),'') 
			,@RequirementCode=isnull(rm.RequirementCode,'--')
			,@RequirementJobTitle=isnull(jtlm.JobTitleText ,'--')
			,@RequirementJobType=isnull(jtm.JobTypeText,'--')
			,@RequirementContractType=isnull(STUFF((SELECT ', ' +  ctm.ContractTypeText
				 FROM RequirementContractTypeTxn rct
		  		 inner join ContractTypeMaster ctm on ctm.ContractTypeID=rct.ContractTypeID
				 WHERE rct.RequirementID = rm.RequirementID
				 FOR XML PATH(''), TYPE)
				.value('.','NVARCHAR(MAX)'),1,2,' '),'--')
			,@RequirementDuration=isnull(rm.RequirementDuration,'--') 
			,@RDCreatedDate=ISNULL(CONVERT(VARCHAR(12),rd.CreatedDate,101) ,'--')
			,@RequirementOpenDate=ISNULL(CONVERT(VARCHAR(12),RM.RequirementOpenDate,101) ,'--')
			,@RequirementAddress=COALESCE(rCT.CityName + ',','')+ COALESCE(rSM.StateShortName + ',','')+ rzcm.ZIPCode
			,@SubmissionBillRate=isnull(sm.BillRateFromClient,'--')
			,@SubmissionPRTypeText=isnull(ptm.PayRateTypeText,'--')
			,@SubmissionPayRate=isnull(sm.PayRateToCandidate,'--')
			,@SelectionID=S.SelectionID
			,@RequirementID=RM.RequirementID
			,@UserEmail=(SELECT  STUFF((
				select ';'+UserEmail  from 
					(Select RM.UserEmail
						from UserMaster RM with(nolock) 						
							where RM.IsActive=1 and  RM.UserID=rut.RequirementManager  
					union 
					   select TL.UserEmail
								from UserMaster TL with(nolock)						
								where TL.IsActive=1 and   TL.UserID=rut.TeamLead 
					union 
						Select AM.UserEmail
								from  UserMaster AM with(nolock) 						
								where AM.IsActive=1 and    AM.UserID=rut.AccountManager
					union 
						Select RC.UserEmail
								from  UserMaster RC with(nolock) 						
								where RC.IsActive=1 and    RC.UserID=rut.ResourceCoordinator
					union
					Select Recruiter.UserEmail
							from  UserMaster Recruiter with(nolock) 						
							where Recruiter.IsActive=1 and    Recruiter.UserID=su.UserId
				   ) as ume 
			FOR XML PATH('')),1,1,''))
		   
		   
	from Selection s with(nolock)
		inner join SingleSelection ss with(nolock) on ss.SelectionID=s.SelectionID
		inner join MultipleSelection ms with(nolock) on ms.SelectionID=s.SelectionID and ms.ActionTaken=3
		inner join SubmissionTXN stxn with(nolock) on stxn.MultipleSelectionID=ms.MultipleSelectionID
		inner join SubmissionMaster sm  with(nolock) on sm.SubmissionID=stxn.SubmissionID
		inner join PayRateTypeMaster ptm  with(nolock) on ptm.PayRateTypeID=sm.PayRateTypeID
		inner join SubmissionByUser su  with(nolock) on su.submissionId=sm.SubmissionID

		inner join CandidateMaster cm with(nolock) on cm.CandidateID=s.CandidateID
		inner join RequirementMaster rm with(nolock) on rm.RequirementID=s.RequirementID

		
		left outer join RequirementLocation rl with(nolock) on rl.RequirementID=rm.RequirementID
		left outer join AddressMaster ram with(nolock) on ram.AddressID=rl.AddressID
		left outer join ZIPCodeMaster rzcm with(nolock) on ram.ZIPCodeID=rzcm.ZIPCodeID
		left outer join CityMASter rCT WITH (NOLOCK) ON rCT.CityID = rZCM.CityID
		left outer join StateMASter rSM WITH (NOLOCK) ON rSM.StateID = rCT.StateID	

		
		left outer join RequirementShiftTimings rst with(nolock) on rm.RequirementID=rst.RequirementID

		left outer join JobTypeMaster jtm with(nolock) on rm.JobTypeID=jtm.JobTypeID

		left outer join JobTitleMaster jtlm with(nolock) on jtlm.JobTitleID=rm.JobTitleID
		
		left outer join RequirementDates rd with(nolock) on rd.RequirementID=rm.RequirementID

		left outer join RequirementUserTxn rut with(nolock) on rm.RequirementID=rut.RequirementID
			where
				ss.SelectionID=@SelectionID
			
			
		IF(@EmailBody IS NOT NULL )
			BEGIN
				declare @reqCode varchar(50)
				declare @EmailText varchar(max)
				set @EmailText=@EmailBody
				declare @url varchar(1000)='http://staging.sourcepros.com/'
				
				set @reqCode=@RequirementCode
				 
				SET @EmailText = Replace(@EmailText,'#SourceProsReqURL#',@url +'Requirement/Details/'+rtrim(ltrim(str(@RequirementID))));
				--SET @EmailText = Replace(@EmailText,'#SubmissionDetailUrl#',@url +'Stages/submissiondetails/?selid='+rtrim(ltrim(str(@SelectionID))) +'&aid=3')
				

				SET @EmailText=REPLACE(@EmailText,'#CandidateName#',@CandidateName)

				SET @EmailText=REPLACE(@EmailText,'#RequirementCode#',@RequirementCode)
				SET @EmailText=REPLACE(@EmailText,'#RequirementJobTitle#',@RequirementJobTitle)
				SET @EmailText=REPLACE(@EmailText,'#RequirementJobType#',@RequirementJobType)
				SET @EmailText=REPLACE(@EmailText,'#RequirementContractType#',@RequirementContractType)
				SET @EmailText=REPLACE(@EmailText,'#RequirementDuration#',@RequirementDuration)
				SET @EmailText=REPLACE(@EmailText,'#RDCreatedDate#',@RDCreatedDate)

				SET @EmailText=REPLACE(@EmailText,'#RequirementOpenDate#',@RequirementOpenDate)
				SET @EmailText=REPLACE(@EmailText,'#RequirementAddress#',@RequirementAddress)
				SET @EmailText=REPLACE(@EmailText,'#SubmissionBillRate#',@SubmissionBillRate)
				SET @EmailText=REPLACE(@EmailText,'#SubmissionPayRate#',@SubmissionPayRate)
				SET @EmailText=REPLACE(@EmailText,'#SubmissionPRType#',@SubmissionPRTypeText)
				SET @RequirementCode ='Ready to Submit Notification For ' + @RequirementCode


				DECLARE @ID INT=0
				
				exec usp_IU_EmailNotificationToUser 
								@UserEmail,
								NULL,
								NULL,
								@RequirementCode,
								@EmailText,
								@FromEmailID,
								@UserID,								
								@ID OUTPUT

				IF (@ID<>0)
					BEGIN
						SELECT @EmailText=emailbody FROM EmailNotificationToUser  WITH(NOLOCK) WHERE EmailNotificationToUserID=@ID
						
						DECLARE @FinaleURL VARCHAR(500)

						SET @FinaleURL=@url +'Stages/submissiondetails/?selid='+rtrim(ltrim(str(@SelectionID))) +'&aid=3&explink='+rtrim(ltrim(str(@ID)))

						SET @EmailText = Replace(@EmailText,'#SubmissionDetailUrl#',@FinaleURL)
						
						UPDATE EmailNotificationToUser 
							SET EmailBody=@EmailText WHERE EmailNotificationToUserID=@ID 
				
					
					--for cloud notification resume review on submission 

						DECLARE @Time DATETIME= GETDATE();
						INSERT INTO [dbo].CloudNotification
						 (IsSend,
						  UserID,
						  CandidateID,
						  CandidateName,
						  RequirementID,
						  RequirementCode,
						  NotificationRequestDateTime,
						  NotificationID,
						  NotificationOpenUrl
						 )

						SELECT 0,TeamLead,@CandidateID,@CandidateName,@RequirementID,@reqCode,GETDATE(),14,@FinaleURL
							FROM RequirementUserTxn WITH(NOLOCK) WHERE RequirementID=@RequirementID
						UNION ALL 
						SELECT 0,AccountManager,@CandidateID,@CandidateName,@RequirementID,@reqCode,GETDATE(),14,@FinaleURL
							FROM RequirementUserTxn WITH(NOLOCK)  WHERE RequirementID=@RequirementID

					--end of cloud notification



					END
			END		
			
		SET NOCOUNT OFF
	END TRY

	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

