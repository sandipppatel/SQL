

 

CREATE VIEW [dbo].[Beta_vw_UserWiseRequirementActionTaken]
AS

 					Select [RequirementID], pvt.UserID,  (Select top 1 DisplayUserName from UserMaster U WITH(NOLOCK) WHERE U.UserID = pvt.UserID) UserName
					   , isnull([Assessment],0) [Assessment],isnull([Prospective],0)[Prospective],isnull([Submission],0)[Submission],
					isnull([Shortlisted],0)[Shortlisted],isnull([Interview],0)[Interview],isnull([Offer Received],0)[Offer Received],isnull([Offer Accepted],0)[Offer Accepted],
					isnull([Not Submitted],0)[Not Submitted],isnull([Rejected],0)[Rejected],isnull([Withdraw],0)[Withdraw]
					From
					(
					Select s.RequirementID ,
					    CASE WHEN AM.ActionID = 7 THEN
							 (Select COUNT(1) from Selection S1 INNER JOIN    
							 MultipleSelection MS1 ON S1.SelectionID = MS1.SelectionID
								 LEFT JOIN OfferAcceptedTXN OAT WITH(NOLOCK) ON OAT.MultipleSelectionID = MS1.MultipleSelectionID
								 LEFT JOIN OfferAcceptedMaster OAM WITH(NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID 
							 WHERE S1.RequirementID = S.RequirementID
							 AND MS1.ActionTaken = 7 
							 AND OAM.HiringStatusID = 2
							 AND MS1.UserID = MS.UserID
							 AND S1.SelectionID = S1.SelectionID)
							 ELSE
							COUNT(1) END CNT
					, AM.ActionName, 
					   MS.UserID 
					   from ActionMaster AM WITH(NOLOCK)
						INNER JOIN  SingleSelection SS WITH(NOLOCK) on SS.ActionID = AM.ActionID
						INNER JOIN MultipleSelection MS WITH(NOLOCK) on Ms.SelectionID=SS.SelectionID and ss.ActionID=Ms.ActionTaken
						INNER JOIN Selection S  WITH(NOLOCK) on S.SelectionID = SS.SelectionID
						  LEFT JOIN UserMaster UM WITH(NOLOCK) ON UM.UserID = MS.UserID
							 Where UM.RoleID  in (8,14,17)
					 group by  AM.ActionID, AM.ActionName,  s.RequirementID, MS.UserID, MS.ActionTaken
					)src
					PIVOT
					(
						max(CNT) For Actionname in ([Assessment],[Prospective],[Submission],[Shortlisted],[Interview],[Offer Received],[Offer Accepted],[Not Submitted],[Rejected],[Withdraw])
					)	AS pvt 
					Group  by  RequirementID, UserID ,[Assessment],[Prospective],[Submission],[Shortlisted],[Interview],[Offer Received],[Offer Accepted],[Not Submitted],[Rejected],[Withdraw]

					--UNION ALL

 
  			--		Select [RequirementID], pvt.UserID,  (Select top 1 DisplayUserName from UserMaster U WITH(NOLOCK) WHERE U.UserID = pvt.UserID) UserName
					--   , isnull([Assessment],0) [Assessment],isnull([Prospective],0)[Prospective],isnull([Submission],0)[Submission],
					--isnull([Shortlisted],0)[Shortlisted],isnull([Interview],0)[Interview],isnull([Offer Received],0)[Offer Received],isnull([Offer Accepted],0)[Offer Accepted],
					--isnull([Not Submitted],0)[Not Submitted],isnull([Rejected],0)[Rejected],isnull([Withdraw],0)[Withdraw]
					--From
					--(
					--Select s.RequirementID ,COUNT(1)CNT, AM.ActionName, 
					--   CASE WHEN MS.ActionTaken > 1 then AssMS.UserID ELSE MS.UserID END  UserID
					   
					--   from ActionMaster AM WITH(NOLOCK)
					--	INNER JOIN  SingleSelection SS WITH(NOLOCK) on SS.ActionID = AM.ActionID
					--	INNER JOIN MultipleSelection MS WITH(NOLOCK) on Ms.SelectionID=SS.SelectionID and ss.ActionID=Ms.ActionTaken
					--	INNER JOIN Selection S  WITH(NOLOCK) on S.SelectionID = SS.SelectionID
					--	LEFT JOIN MultipleSelection AssMS WITH (NOLOCK)
					--		 ON AssMS.SelectionID=S.SelectionID AND AssMS.ActionTaken = 1
					--	  LEFT JOIN UserMaster UM WITH(NOLOCK) ON UM.UserID = AssMS.UserID
					--		 Where UM.RoleID  in (10)
					-- group by  AM.ActionID, AM.ActionName,  s.RequirementID, AssMS.UserID,  MS.UserID, MS.ActionTaken
					--)src
					--PIVOT
					--(
					--	max(CNT) For Actionname in ([Assessment],[Prospective],[Submission],[Shortlisted],[Interview],[Offer Received],[Offer Accepted],[Not Submitted],[Rejected],[Withdraw])
					--)	AS pvt 
					--Group  by  RequirementID, UserID ,[Assessment],[Prospective],[Submission],[Shortlisted],[Interview],[Offer Received],[Offer Accepted],[Not Submitted],[Rejected],[Withdraw]

GO

