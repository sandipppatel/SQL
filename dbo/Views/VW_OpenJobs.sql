

CREATE VIEW [dbo].[VW_OpenJobs]
--/*===============================================
----	Author	   : Sunil Jadhav
----	Created On : 01-Aug-2022
----	Decription : It is generic view for getting the Open Jobs records from sourcepros 
----	Parameters : SELECT Top 10 * from [dbo].[VW_OpenJobs]
-- */===============================================
AS
            SELECT  RM.RequirementID,
			        RM.PositionsOpened,
			        RM.ClientID,
					RM.DepartmentID,
					ReqLocation.StateID,
					RD.CreatedDate,
					RST.StatusID,
					RM.CostCenterNumber
             FROM dbo.RequirementMaster RM WITH (NOLOCK)
                  INNER JOIN vw_RequirementLocation AS ReqLocation WITH (NOLOCK) ON ReqLocation.RequirementID = RM.RequirementID
                  --INNER JOIN @tmpLocation tt ON tt.LocationID = ReqLocation.StateID
				  INNER JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RM.RequirementID = RST.RequirementID
				  INNER JOIN RequirementDates RD WITH (NOLOCK) ON RM.RequirementID = RD.RequirementID
				  --INNER JOIN @TblRequirement T ON T.RequirementID=RM.RequirementID  
				  WHERE RM.ClientID <> 110

GO

