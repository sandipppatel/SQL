

CREATE VIEW [dbo].[vw_InterviewReference]
as 
Select rm.RequirementID, rm.RequirementCode
	  ,um.UserID,um.DisplayUserName
	  ,count(distinct s.CandidateID) as total
	  ,count( totalRef) totalRef
	  ,intm.CreationDate
 from 

RequirementAssignTxn rat WITH(NOLOCK)
inner join RequirementMaster rm WITH(NOLOCK) on rm.RequirementID=rat.RequirementID
inner join UserMaster um WITH(NOLOCK) on um.UserID=rat.UserID and RoleID=8--TR
inner join (Select ms.UserID,ms.SelectionID,s.RequirementID
				 from MultipleSelection ms WITH (NOLOCK)
				 inner join selection s WITH (NOLOCK) on s.SelectionID=ms.SelectionID
				where ms.ActionTaken=3  ) subm on subm.UserID=rat.userid 
											and subm.RequirementID=rat.RequirementID
inner join  MultipleSelection intm WITH (NOLOCK) on intm.SelectionID=subm.SelectionID and ActionTaken=5
inner join selection s WITH (NOLOCK) on s.SelectionID=intm.SelectionID			
left join (select COUNT(0) totalRef ,CandidateID
				from CandidateReference   WITH (NOLOCK)
				group by  CandidateID)cr on  cr.CandidateID=s.CandidateID
 
group by rm.RequirementCode, rm.RequirementID,um.UserID
	  ,um.DisplayUserName,intm.CreationDate

GO

