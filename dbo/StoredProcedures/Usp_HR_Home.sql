CREATE PROCEDURE [Usp_HR_Home]
	/*
Author		: Nikita
Created On	: 28/08/2015
Description	: Usp_CandidateMatches_Interview details...............
Parameters	:
			EXEC  [dbo].[Usp_HR_Home]
				@PageNo = 1,
				@PageSize = 50	
				,@ActionID  =7
*/
	@PageNo INT = 1
	,@PageSize INT = 10
	,@ActionID int =5
	,@ClientAccountTypeID INT = 0
	
AS
BEGIN
	BEGIN TRY
		---SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
		SET NOCOUNT ON

		IF @PageSize IS NULL
			SET @PageSize = 10

		DECLARE @firstRecord INT

		SET @firstRecord = (@pageNo - 1) * @pageSize

		if(@ActionID=5)--interview
		begin
			Select s.SelectionID
					,rm.RequirementCode				   
				   ,clm.ClientName+ISNULL(' / '+cctx.ClientContactName,'') as 'Client'
				   ,ISNULL(cm.FirstName,'')+ISNULL(' '+cm.LastName,'') as 'CandidateName'
				   ,cm.CandidateID
				   ,rm.RequirementID
				   ,im.InterviewID
				   ,CM.Home
				   ,CM.Mobile
				   ,CM.Fax
				   ,CM.Work
				   ,CM.WorkExt
				   ,PayRateToCandidate =(SELECT isnull(convert(varchar,sm.PayRateToCandidate) + ' / ','')+ PT.PayRateTypeText as PayRateToCandidate
										FROM SubmissionMaster SM WITH (NOLOCK)  
										INNER JOIN SubmissionTXN sTxn WITH (NOLOCK) 
										ON sTxn.SubmissionID= SM.SubmissionID
										INNER JOIN MultipleSelection MS WITH (NOLOCK) ON MS.MultipleSelectionID= stxn.MultipleSelectionID
										INNER JOIN PayRateTypeMaster PT WITH (NOLOCK) ON PT.PayRateTypeID= SM.PayRateTypeID
										where Ms.ActionTaken=3 and MS.SelectionID=S.SelectionID) 
				   ,BillRateFromClient =(SELECT isnull(convert(varchar,sm.BillRateFromClient) + ' / ','')+ PT.PayRateTypeText 
															FROM SubmissionMaster SM WITH (NOLOCK)  
															INNER JOIN SubmissionTXN sTxn WITH (NOLOCK) 
															ON sTxn.SubmissionID= SM.SubmissionID
															INNER JOIN MultipleSelection MS WITH (NOLOCK) ON MS.MultipleSelectionID= stxn.MultipleSelectionID
															INNER JOIN PayRateTypeMaster PT WITH (NOLOCK) ON PT.PayRateTypeID= SM.PayRateTypeID
															where Ms.ActionTaken=3 and MS.SelectionID=S.SelectionID) 
					,irm.InterviewResultText 
					,im.InterviewDateTime 
					,im.InterviewAppeal	
					,im.InterviewResultID
					,InterviewRefCount = (SELECT COUNT(CF.CandidateID)
									FROM CandidateReference CF WITH (NOLOCK)
									WHERE CF.CandidateID = CM.CandidateID)
					,COUNT( sS.SingleSelectionID) OVER () TotalCount													
			from SingleSelection ss
				inner join Selection s on s.SelectionID=ss.SelectionID
				inner join MultipleSelection ms on ms.SelectionID=ss.SelectionID and ms.ActionTaken=ss.ActionID
				inner join RequirementMaster rm on rm.RequirementID=s.RequirementID				
				inner join CandidateMaster cm on cm.CandidateID=s.CandidateID
				left join InterviewTXN itxn on itxn.MultipleSelectionID=ms.MultipleSelectionID
				left join InterviewMaster im on itxn.InterviewID=im.InterviewID				
				left join InterviewResultMaster irm on irm.InterviewResultID=im.InterviewResultID								
				inner join ClientMaster clm on rm.ClientID=clm.ClientID
				left join RequirementVMSManager rvm on rm.RequirementID=rvm.RequirementID
				left join ClientContactTxn cctx on cctx.ClientContactTxnID=rvm.ClientContactTxnID
			where ActionID=@ActionID 
			and((@ClientAccountTypeID<>0 and clm.ClientAccountTypeID=@ClientAccountTypeID)
					OR
					(@ClientAccountTypeID=0 and 1=1))
			--and ActionTakenDate >= DATEADD(month, -3, GETDATE())
				ORDER BY sS.SingleSelectionID ASC Offset @firstRecord rows

				FETCH NEXT @pageSize rows ONLY;
		end
		else if(@ActionID=6)--offer Recieved
		begin
			Select s.SelectionID
					,rm.RequirementCode
					,cm.CandidateID
				    ,rm.RequirementID
					,ORM.OfferReceivedID
					,clm.ClientName+ISNULL(' / '+cctx.ClientContactName,'') as 'Client'
				    ,ISNULL(cm.FirstName,'')+ISNULL(' '+cm.LastName,'') as 'CandidateName'
					,CM.Home
					,CM.Mobile
					,CM.Fax
					,CM.Work
					,CM.WorkExt
					,PayRateToCandidate =isnull(convert(varchar,ORI.PayRateToCandidate) + '/','0.00')+ PT.PayRateTypeText 
					,BillRateFromClient =isnull(convert(varchar,ORI.BillRateFromClient) + '/','0.00')+ PT.PayRateTypeText 
					,ms.ActionTakenDate 		
					,ORM.IsOfferReceived 
					,COUNT( sS.SingleSelectionID) OVER () TotalCount
			 from SingleSelection ss
					inner join Selection s on s.SelectionID=ss.SelectionID
					inner join MultipleSelection ms on ms.SelectionID=ss.SelectionID and ms.ActionTaken=ss.ActionID
					inner join RequirementMaster rm on rm.RequirementID=s.RequirementID
					
					left join CandidateMaster cm on cm.CandidateID=s.CandidateID

					left outer join OfferReceivedTXN rTxn WITH (NOLOCK) ON rTxn.MultipleSelectionID= MS.MultipleSelectionID
					left outer join OfferReceivedMaster ORM WITH (NOLOCK) ON ORM.OfferReceivedID= rTxn.OfferReceivedID
					left outer join OfferReceivedInformation ORI WITH (NOLOCK) ON ORI.OfferReceivedID= ORM.OfferReceivedID
					left outer JOIN PayRateTypeMaster PT WITH (NOLOCK) ON PT.PayRateTypeID= ORI.PayRateTypeID

					inner join ClientMaster clm on rm.ClientID=clm.ClientID
					left join RequirementVMSManager rvm on rm.RequirementID=rvm.RequirementID
					left join ClientContactTxn cctx on cctx.ClientContactTxnID=rvm.ClientContactTxnID
				where ActionID=@ActionID 
				and((@ClientAccountTypeID<>0 and clm.ClientAccountTypeID=@ClientAccountTypeID)
					OR
					(@ClientAccountTypeID=0 and 1=1))
				--and ActionTakenDate >= DATEADD(month, -3, GETDATE())
					ORDER BY sS.SingleSelectionID ASC Offset @firstRecord rows
					FETCH NEXT @pageSize rows ONLY;
		end
		else if(@ActionID=7)--offer Accepted	
		begin
			Select s.SelectionID
					,rm.RequirementCode
					,cm.CandidateID
					,rm.RequirementID
					,OAM.OfferAcceptedID
					,clm.ClientName+ISNULL(' / '+cctx.ClientContactName,'') as 'Client'
				    ,ISNULL(cm.FirstName,'')+ISNULL(' '+cm.LastName,'') as 'CandidateName'
					,CM.Home
					,CM.Mobile
					,CM.Fax
					,CM.Work
					,CM.WorkExt
					,isnull(convert(varchar,OAM.PayRateToCandidate) + '/','')+ PT.PayRateTypeText as PayRateToCandidate
					,isnull(convert(varchar,OAM.BillRateFromClient) + '/','')+ PT.PayRateTypeText as BillRateFromClient
					,ms.ActionTakenDate 	
					,HSM.HiringStatusText 
					,COUNT( sS.SingleSelectionID) OVER () TotalCount
			from SingleSelection ss
					inner join Selection s on s.SelectionID=ss.SelectionID
					inner join MultipleSelection ms on ms.SelectionID=ss.SelectionID and ms.ActionTaken=ss.ActionID
					inner join RequirementMaster rm on rm.RequirementID=s.RequirementID
					
					inner join CandidateMaster cm on cm.CandidateID=s.CandidateID

					left JOIN OfferAcceptedTXN oTxn WITH (NOLOCK) ON oTxn .MultipleSelectionID= MS.MultipleSelectionID
					left JOIN OfferAcceptedMaster OAM WITH (NOLOCK) ON OAM.OfferAcceptedID= oTxn .OfferAcceptedID
					left JOIN HiringStatusMaster HSM WITH (NOLOCK) ON HSM.HiringStatusID= OAM.HiringStatusID
					left JOIN PayRateTypeMaster PT WITH (NOLOCK) ON PT.PayRateTypeID= OAM.PayRateTypeID
	
					inner join ClientMaster clm on rm.ClientID=clm.ClientID
					left join RequirementVMSManager rvm on rm.RequirementID=rvm.RequirementID
					left join ClientContactTxn cctx on cctx.ClientContactTxnID=rvm.ClientContactTxnID
			where ActionID=@ActionID
			and((@ClientAccountTypeID<>0 and clm.ClientAccountTypeID=@ClientAccountTypeID)
					OR
					(@ClientAccountTypeID=0 and 1=1)) 
			--and ActionTakenDate >= DATEADD(month, -3, GETDATE())
				ORDER BY sS.SingleSelectionID ASC Offset @firstRecord rows
		FETCH NEXT @pageSize rows ONLY;
		end
		


		SET NOCOUNT OFF
	END TRY

	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

