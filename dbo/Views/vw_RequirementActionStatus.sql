CREATE VIEW [dbo].[vw_RequirementActionStatus]
 
 as  
					Select [RequirementID], isnull([Assessment],0) [Assessment],isnull([Prospective],0)[Prospective],isnull([Submission],0)[Submission],
					isnull([Shortlisted],0)[Shortlisted],isnull([Interview],0)[Interview],isnull([Offer Received],0)[Offer Received],isnull([Offer Accepted],0)[Offer Accepted],
					isnull([Not Submitted],0)[Not Submitted],isnull([Rejected],0)[Rejected],isnull([Withdraw],0)[Withdraw]
					From
					(
					Select s.RequirementID ,COUNT(1)CNT, AM.ActionName from ActionMaster AM WITH(NOLOCK)
						INNER JOIN  SingleSelection SS WITH(NOLOCK) on SS.ActionID = AM.ActionID
						INNER JOIN MultipleSelection MS WITH(NOLOCK) on Ms.SelectionID=SS.SelectionID and ss.ActionID=Ms.ActionTaken
						INNER JOIN Selection S  WITH(NOLOCK) on S.SelectionID = SS.SelectionID
					 group by  AM.ActionID, AM.ActionName,  s.RequirementID
					)src
					PIVOT
					(
						max(CNT) For Actionname in ([Assessment],[Prospective],[Submission],[Shortlisted],[Interview],[Offer Received],[Offer Accepted],[Not Submitted],[Rejected],[Withdraw])
					)	AS pvt 
					Group  by  RequirementID ,[Assessment],[Prospective],[Submission],[Shortlisted],[Interview],[Offer Received],[Offer Accepted],[Not Submitted],[Rejected],[Withdraw]

GO

