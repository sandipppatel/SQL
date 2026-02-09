
 


CREATE VIEW [dbo].[vw_SubmissionByUser]
as 
SELECT   COUNT(MS.MultipleSelectionID) OVER() TotalCount
				,CMs.ClientName
				,RM.RequirementID
				,RM.RequirementCode
				,CM.CandidateID
				,ISNULL(nullif(CONCAT(FirstName,' ',NULLIF(CONCAT(LastName,' '),' ')),''),cm.Email)AS CandidateName
				,CM.Email
				,am.ActionName as CurrentAction
				,ms.ActionTakenDate as 'ActionTakenDate'
				,SU.SubmissionDate as 'SubmissionDate'
				,UM.DisplayUserName as SubmittedBy
				,Um.UserID
				,UM.RoleID
				,SubmissionStatus = CASE WHEN sm.SubmissionStatus  =1 THEN 'Pending' ELSE 'Submit' END
				,CASE WHEN rat.CreatedDate IS NULL THEN  
					(Select MIN(CreatedDate) from RequirementAssignTxn WITH(NOLOCK) where rm.RequirementID = RequirementID GROUP BY RequirementID )
					ELSE 
						rat.CreatedDate 
					END AS CreatedDate
				 
			 FROM MultipleSelection MS WITH (NOLOCK) 
				inner join SingleSelection SS WITH (NOLOCK) 					on ss.SelectionID=MS.SelectionID
				inner join Selection S WITH (NOLOCK) 					on S.SelectionID=Ms.SelectionID
				INNER JOIN dbo.SubmissionTXN AS ST WITH (NOLOCK)					ON ST.MultipleSelectionID = MS.MultipleSelectionID
				INNER JOIN dbo.SubmissionMaster AS SM WITH (NOLOCK) 					ON SM.SubmissionID = ST.SubmissionID
				LEFT JOIN dbo.SubmissionByUser AS SU WITH (NOLOCK) ON SU.submissionId = SM.SubmissionID
				inner Join CandidateMaster CM WITH (NOLOCK) 					on S.CandidateID=CM.CandidateID
				inner join RequirementMaster RM  WITH (NOLOCK) 					on S.RequirementID=RM.RequirementID	
				inner join JobTitleMaster JTM  WITH (NOLOCK) 					on JTM.JobTitleID=RM.JobTitleID
				inner join ClientMaster CMs WITH (NOLOCK) 					on cms.ClientID=RM.ClientID
				inner join ActionMaster AM WITH (NOLOCK) 					on SS.ActionID=AM.ActionID
				 
				inner join UserMaster UM WITH (NOLOCK)					on um.UserID = Ms.UserID	
				LEFT join RequirementAssignTxn rat WITH(NOLOCK)			ON  rm.RequirementID = rat.RequirementID  and UM.UserID = rat.UserID

			 

			WHERE SS.ActionID >= 3 
				AND SM.SubmissionStatus = 2
				AND MS.ActionTaken = 3
				--Order by RequirementID desc, UM.RoleID

GO

