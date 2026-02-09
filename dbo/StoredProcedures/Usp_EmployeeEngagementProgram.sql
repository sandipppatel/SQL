CREATE PROCEDURE [Usp_EmployeeEngagementProgram]
/*
	Author		:	Shailesh Desai
	Created date:	24-Sept-2014
	Description :	Get Employee Hired List.....
 	Parameters	:	Exec [Usp_EmployeeEngagementProgram] 
 						@PageNo =1,
						@PageSize =2000
*/
 --Declare
 	@UserId INT = 0
	--,@PageSize INT = 0
	
	 
	
AS       
BEGIN          
	BEGIN TRY
	SET NOCOUNT ON; 
	--declare @cnt int = 0, @firstRecord int	
	--SET @firstRecord = (@pageNo - 1) * @pageSize	
	
		SELECT	
						   CM.CandidateID,
						   CM.FirstName,
						   CM.LastName,
						   EmailTo=CM.Email,
						   CLM.ClientID,
						   CLM.ClientName,
						   CTM.CityName,
						   STM.StateName,
						   OfferAcceptedStartDate=convert(varchar(12),OAM.OfferAcceptedStartDate,101),
						   OfferAcceptedEndDate = convert(varchar(12),ISNULL(EE.EmploymentExpectedEndDate,OAM.OfferAcceptedEndDate),101),
						   RM.RequirementID,
						   RM.RequirementCode,
						   JTM.JobTitleText,
						   CCT.ClientContactName,
						   EOATXN.EmploymentOATXNID,
						   S.SelectionID,
						   OAM.OfferAcceptedID,
						   CAT.ClientAccountName,
						   DATEDIFF(day,GETDATE(),ISNULL(ISNULL(EE.EmploymentExpectedEndDate,OAM.OfferAcceptedEndDate),GETDATE())) AS EndDateDiff,
						   Count(1)Over() as TotalCount,
						   FurloughCount = (Select Count(1) From EmployeeFurlough EF WITH (NOLOCK) Where EF.EmploymentOATXNID = EOATXN.EmploymentOATXNID),
						   VerificationCount = (Select Count(1) From EmploymentVerification EV WITH (NOLOCK) Where EV.EmploymentOATXNID = EOATXN.EmploymentOATXNID),
						   CounselingCount = (Select Count(1) From EmploymentCounselling WITH (NOLOCK) Where EmploymentOATXNID = EOATXN.EmploymentOATXNID),
						   TrainingCount = (Select Count(1) From EmploymentTraining WITH (NOLOCK) Where EmploymentOATXNID = EOATXN.EmploymentOATXNID),
						   TerminateCount = (Select Count(1) From ContractorTerminationRequest WITH (NOLOCK) Where EmploymentOATXNID = EOATXN.EmploymentOATXNID),
						   SponsorshipCount = (Select Count(1) From EmploymentSponsorship WITH (NOLOCK) Where EmploymentOATXNID = EOATXN.EmploymentOATXNID),
						   ShiftCount = (Select Count(1) From EmploymentShiftChange WITH (NOLOCK) Where EmploymentOATXNID = EOATXN.EmploymentOATXNID),
						   SMSCount = (Select Count(1) From SMSMaster SM WITH (NOLOCK)
										  INNER JOIN UserMaster UM WITH(NOLOCK) ON UM.UserID = SM.UserID
								Where UM.RoleID = 23 AND SM.CandidateID = S.CandidateID),
						   CallCount =  (Select Count(1) From CandidateCallConversationTxn SM WITH (NOLOCK)
										  INNER JOIN UserMaster UM WITH(NOLOCK) ON UM.UserID = SM.UserID
								Where UM.RoleID = 23 AND SM.CandidateID = S.CandidateID),
							EmailCount = (SELECT COUNT(1) FROM EmailReceiveFromSvcMaster rvc WITH (NOLOCK)
											INNER JOIN EmailReceiveFromSvcCandidate rvcCan WITH (NOLOCK) ON rvcCan.EmailReceiveFromSvcID = rvc.EmailReceiveFromSvcID			
											WHERE rvcCan.CandidateID = S.CandidateID AND rvc.EmailTo LIKE '%rangamcares@rangam.com%')									    
				   FROM Selection S WITH (NOLOCK)
				   INNER JOIN MultipleSelection MS WITH (NOLOCK) ON MS.SelectionID = S.SelectionID
				   INNER JOIN SingleSelection SS WITH(NOLOCK) ON SS.SelectionID = MS.SelectionID
				   INNER JOIN CandidateMaster AS CM WITH (NOLOCK) ON CM.CandidateID = S.CandidateID
				   INNER JOIN RequirementMaster RM WITH (NOLOCK) ON RM.RequirementID = S.RequirementID
				   INNER JOIN JobTitleMaster JTM WITH(NOLOCK)	ON JTM.JobTitleID=RM.JobTitleID
				   left outer join RequirementVMSManager RVM WITH(NOLOCK) ON RVM.RequirementID = RM.RequirementID
				   left outer join ClientContactTxn CCT WITH(NOLOCK) ON CCT.ClientContactTxnID = RVM.ClientContactTxnID
				   LEFT JOIN ClientMaster CLM WITH (NOLOCK) ON CLM.ClientID = RM.ClientID
				   Left JOIN ClientHolding CH WITH (NOLOCK) ON CH.ClientID = RM.ClientID
				   LEFT JOIN ClientAccountType CAT WITH (NOLOCK) ON CAT.ClientAccountTypeID = CLM.ClientAccountTypeID
				   LEFT JOIN OfferAcceptedTXN OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID
				   LEFT OUTER JOIN OfferAcceptedMaster OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID
				   LEFT OUTER JOIN EmploymentOfferAcceptedTXN EOATXN WITH (NOLOCK) ON EOATXN.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID
				   LEFT OUTER JOIN EmploymentMaster EM WITH (NOLOCK) ON EM.EmploymentMasterID = EOATXN.EmploymentMasterID
				   LEFT OUTER JOIN Employment AS E WITH (NOLOCK) ON E.EmploymentOATXNID = EOATXN.EmploymentOATXNID
				   LEFT OUTER JOIN
					 ( SELECT EmploymentOATXNID,
							  EmploymentExpectedEndDate,
							  ROW_NUMBER() OVER(PARTITION BY EmploymentOATXNID
												ORDER BY ModifiedDate DESC)destrank
					  FROM EmploymentEnd) EE ON EE.EmploymentOATXNID = EOATXN.EmploymentOATXNID AND destrank=1
				   LEFT OUTER JOIN EmploymentProjectStatusDetail EPST WITH (NOLOCK) ON EPST.EmploymentOATXNID = EOATXN.EmploymentOATXNID				  
				   LEFT OUTER JOIN EmploymentProjectStatusMaster AS EPSM  WITH (NOLOCK) ON EPST.EmploymentProjectStatusMasterID=EPSM.EmploymentProjectStatusMasterID --       Left outer join dbo.EmploymentEnd as EE on EE.EmploymentOATXNID =  EOATXN.OfferAcceptedTXNID
				   Left OUTER JOIN CandidateContactTxn CTX WITH (NOLOCK) ON CTX.CandidateID = CM.CandidateID
				   Left OUTER JOIN AddressMaster AM WITH (NOLOCK) ON AM.AddressID = CTX.AddressID
				   Left OUTER JOIN ZIPCodeMaster ZM WITH (NOLOCK) ON ZM.ZIPCodeID = AM.ZIPCodeID
				   Left OUTER JOIN CityMaster CTM WITH (NOLOCK) ON CTM.CityID = ZM.CityID
				   Left OUTER JOIN StateMaster STM WITH (NOLOCK) ON STM.StateID = CTM.StateID
				   WHERE RM.ClientID <> 110 
						AND EPSM.EmploymentProjectStatusMasterID = 1  --in (4,5,7,8)
						AND OAM.HiringStatusID = 2
						AND MS.ActionTaken=7
						AND SS.ActionID = 7 
						--AND  CH.RangamCareID = @UserId
						AND ((@UserId <> 0 AND CH.RangamCareID = @UserId)
                           OR (@UserId = 0 AND 1 = 1))
				   ORDER BY ISNULL(EE.EmploymentExpectedEndDate,OAM.OfferAcceptedEndDate) ASC


				 --Offset @firstRecord rows
	--FETCH NEXT @PAGESIZE ROWS ONLY OPTION (RECOMPILE);
	
	END TRY       
	BEGIN CATCH
			EXEC uspErrorHandling 
	END CATCH;
END

GO

