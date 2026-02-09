CREATE VIEW [dbo].[VW_PipelinedJob]
/*
				Created By : Kunal Adhikari
				Created Date: 01 Nov 2022
				Description : Generic view for report uses
			
*/
AS
SELECT RM.CompanyID,RM.ClientID,RM.DepartmentID,RM.CostCenterNumber,ReqLocation.CityID,RM.RequirementID,RST.StatusID
FROM dbo.RequirementMaster RM WITH (NOLOCK)
                  INNER JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RM.RequirementID = RST.RequirementID
                                                                       AND RST.StatusID = 7
                  LEFT JOIN vw_RequirementLocation AS ReqLocation WITH (NOLOCK) ON ReqLocation.RequirementID = RM.RequirementID

GO

