CREATE VIEW [dbo].[VW_SC_AdminHeader_RequirementPosition]      
/*      
    Created By : Kunal Adhikari      
    Created Date: 26 Apr 2024      
    Description : Generic view for report uses      
         
*/      
AS SELECT PositionsOpened,RM.RequirementID,RM.CostCenterNumber,ReqLocation.CityID,ReqLocation.StateID,RM.ClientID,RM.DepartmentID,rm.CompanyID       
FROM dbo.RequirementMaster RM WITH (NOLOCK)      
    INNER JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RM.RequirementID = RST.RequirementID      
                                                                       AND RST.StatusID = 1 AND RST.StatusID <> 7      
                  LEFT JOIN vw_RequirementLocation AS ReqLocation WITH (NOLOCK) ON ReqLocation.RequirementID = RM.RequirementID

GO

