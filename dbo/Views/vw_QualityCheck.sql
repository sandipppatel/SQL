

CREATE VIEW [dbo].[vw_QualityCheck]
as
Select top 100 percent	 RM.RequirementID, rm.RequirementCode
	 , um.UserID, um.DisplayUserName
	 ,COUNT(distinct sel.SelectionID) as Total
	 ,count(CASE WHEN ids.ResumeStatus =0
	                  THEN  ids.ResumeStatus
                      END) AS 'rejected count'
	,rat.CreatedDate
 from 

RequirementAssignTxn rat
inner join RequirementMaster rm on rm.RequirementID=rat.RequirementID
inner join UserMaster um on um.UserID=rat.UserID and RoleID=8--TR
inner join (
		SELECT  s.RequirementID
				,s.SelectionID
				,ms.UserID
				--,ms.ActionTaken 
		from MultipleSelection ms
			inner join Selection s on s.SelectionID=ms.SelectionID 
			where ms.ActionTaken>2
		
) sel on  rm.RequirementID=sel.RequirementID and sel.UserID=rat.UserID

inner join IntensityDetailSelection ids on sel.SelectionID=ids.SelectionID
inner join IntensityMaster IM on IM.IntensityMasterID = ids.IntensityMasterID
Where IM.IntensityMasterID in (1,2,4,7)
group by rm.RequirementCode , RM.RequirementID,
	  um.DisplayUserName,rat.CreatedDate,um.UserID

GO

