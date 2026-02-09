CREATE PROCEDURE [Usp_Report_ByRole] 
/*
Author		:	Sandip Patel.
Created ON.	:	30/09/2015
Description :	Summary Report By Role............
Parameter	:	Exec [Usp_Report_ByRole]  @PageNo  = 1,
				@PageSize  = 500,	
				@UserID  = 360,
				@StartDate  = '2013-07-01',
				@EndDate = '2015-08-26'	
*/
 	@PageNo INT=1
	,@PageSize INT=10
	,@UserID int=NULL
	,@StartDate datetime = null--N'2010-06-01',
	,@EndDate datetime = null--N'2015-09-01'
	
AS
BEGIN
	BEGIN TRY
	 
		SET NOCOUNT ON

		IF @PageSize IS NULL
			SET @PageSize =10
			
		DECLARE @firstRecord int
		
		SET @firstRecord = (@pageNo - 1) * @pageSize 
				
	 
			IF OBJECT_ID('tempdb..#RequirementIDs') is not null
			BEGIN
				DROP Table #RequirementIDs 
			END
			
			--Create Table #RequirementIDs (RequirementID int)
			
			 
				 	Select [RequirementID], isnull([Assessment],0) [Assessment],isnull([Prospective],0)[Prospective],isnull([Submission],0)[Submission],
					isnull([Shortlisted],0)[Shortlisted],isnull([Interview],0)[Interview],isnull([Offer Received],0)[Offer Received],isnull([Offer Accepted],0)[Offer Accepted],
					isnull([Not Submitted],0)[Not Submitted],isnull([Rejected],0)[Rejected],isnull([Withdraw],0)[Withdraw]
					into #RequirementIDs  From
					(
					Select s.RequirementID ,COUNT(1)CNT, AM.ActionName from ActionMaster AM WITH(NOLOCK)
						left outer join  MultipleSelection MS WITH(NOLOCK) on Ms.ActionTaken = AM.ActionID
						left outer join Selection S  WITH(NOLOCK) on S.SelectionID=MS.SelectionID
						left outer join SubmissionTXN SBT  WITH(NOLOCK) on SBT.MultipleSelectionID = MS.MultipleSelectionID
						left outer join SubmissionMaster SM WITH(NOLOCK) on SM.SubmissionID = SBT.SubmissionID
						where CONVERT(VARCHAR(6),MS.ActionTakenDate,12) >= CONVERT(VARCHAR(6),convert(date,@StartDate),12) 
						AND CONVERT(VARCHAR(6),MS.ActionTakenDate,12) <= CONVERT(VARCHAR(6),convert(date,@EndDate),12)
						AND MS.UserID = @UserID	
						AND (((AM.ActionID = 3 ) AND SM.SubmissionStatus = 2)
								OR
							((AM.ActionID <> 3) and 1=1))
					 group by  AM.ActionID, AM.ActionName,  s.RequirementID
					)src
					PIVOT
					(
						max(CNT) For Actionname in ([Assessment],[Prospective],[Submission],[Shortlisted],[Interview],[Offer Received],[Offer Accepted],[Not Submitted],[Rejected],[Withdraw])
					)	AS pvt 
					Group  by  RequirementID ,[Assessment],[Prospective],[Submission],[Shortlisted],[Interview],[Offer Received],[Offer Accepted],[Not Submitted],[Rejected],[Withdraw] 
			
			
					select ROW_NUMBER() OVER(ORDER BY RM.RequirementID) AS  RecordNo, 
					RAT.*,
					RM.RequirementCode as JobCode, 
					CM.ClientName as Client, 
					JTM.JobTitleText as JobTitle,
					(Select  DisplayUserName from UserMaster WITH(NOLOCK) where UserID = @UserID) as [User],
					UEmailSent.EmailSent ,
					TR = STUFF((SELECT ', ' + UM.DisplayUserName
										from UserMaster UM WITH(NOLOCK)	
										inner join 
												RequirementAssignTxn RAT WITH(NOLOCK) on UM.UserID=RAT.UserID
										Where UM.IsActive=1 
										AND UM.RoleID = 8 --TR role, if req. assign to any other role, please include that role id
										AND RAT.IsRequirementAssignedActive=1										 
										AND RAT.RequirementID=RM.RequirementID
										FOR XML PATH('')), 1, 1, ''),
					Keywords = STUFF((select DISTINCT '<br /> '  + RSS.SearchString 
												from RequirementSearchString RSS  WITH(NOLOCK)
												where RSS.RequirementID = RM.RequirementID
												FOR XML PATH('')), 1, 1, ''), 
					RD.CreatedDate,
					CallC.VM ,
					CallCnv.Calls 
					,(select count(0) from EmailReceiveFromSvcRequirement where RequirementID=RM.RequirementID)as InBox 
					,(select count(0) from EmailToCandidate where RequirementID=RM.RequirementID)as OutBox
					,Count(1) Over() as TotalCount
					,[MailBySA] = ISNULL((
									SELECT COUNT(1) AS Emails
									FROM EmailToCandidate ETC WITH (NOLOCK)
									INNER JOIN RequirementMaster RM1 WITH (NOLOCK) ON ETC.RequirementID = RM1.RequirementID
									WHERE Exists (Select 1 from MultipleSelection MS WITH(NOLOCK) 
															INNER JOIN Selection S WITH(NOLOCK)ON S.SelectionID = Ms.SelectionID
															Where MS.ActionTaken = 1 and S.RequirementID = ETC. RequirementID
															And ETC.UserID  = MS.UserID
															AND S.RequirementID = RAT.RequirementID
															)
										AND RAT.RequirementID = ETC.RequirementID
										AND ETC.UserID = @UserID
									), 0) 
					,[SubmissionBySA] = ISNULL(
					(
						Select Count(1) from MultipleSelection MS1 WITH(NOLOCK)
						Where SelectionID in ( 
												Select MS.SelectionID from MultipleSelection MS WITH(NOLOCK) 
															INNER JOIN Selection S WITH(NOLOCK)ON S.SelectionID = Ms.SelectionID
															Where MS.ActionTaken = 1  
															And MS.UserID  = @UserID
															AND S.RequirementID = RAT.RequirementID
											)
							AND MS1.ActionTaken = 3
					),0)									
			from #RequirementIDs RAT
				inner join RequirementMaster RM  WITH(NOLOCK)	on RAT.RequirementID=RM.RequirementID
				left outer join RequirementDates RD WITH(NOLOCK) on RD.RequirementID=RM.RequirementID				
				inner join ClientMaster CM WITH(NOLOCK)	on CM.ClientID=RM.ClientID
				left outer join JobTitleMaster JTM WITH(NOLOCK)	on RM.JobTitleID = JTM.JobTitleID
				 
				Left Outer Join
				(
					Select ETC.RequirementID , COUNT(1) EmailSent
									from EmailToCandidate ETC  WITH(NOLOCK)
									INNER join EmailToCandidateTxn ETXN with(nolock) on ETXN.EmailToCandidateID=etc.EmailToCandidateID
									where UserID = @UserID 
									group by ETC.RequirementID 
				
				)UEmailSent on UEmailSent.RequirementID = RM.RequirementID
				Left Outer Join
				(
					select RequirementID, COUNT(0)VM from CallConversation CC WITH(NOLOCK)
						inner join CandidateCallConversationTxn CCT WITH(NOLOCK)	 on CCT.CallConversationID = CC.CallConversationID
						where TemplateID=12  and UserID = @UserID
						Group by RequirementID
				)CallC on Callc.RequirementID = RM.RequirementID
				Left Outer Join
				(
					select RequirementID, COUNT(0)Calls from CallConversation CC WITH(NOLOCK)
						inner join CandidateCallConversationTxn CCT WITH(NOLOCK)	 on CCT.CallConversationID = CC.CallConversationID
						where TemplateID <> 12   and UserID = @UserID
						Group by RequirementID
				)CallCnv on CallCnv.RequirementID = RM.RequirementID
			ORDER BY RM.RequirementCode
			OFFSET @firstRecord  Rows 
				Fetch Next @pageSize ROws Only OPTION (RECOMPILE);
			 
					
					
					
		SET NOCOUNT OFF;
	END TRY       
	BEGIN CATCH
		IF (@@ERROR <> 0)
		BEGIN
			EXEC uspErrorHandling
		END
	END CATCH;
END

GO

