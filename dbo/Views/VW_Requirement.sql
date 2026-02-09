CREATE VIEW [dbo].[VW_Requirement]
/*
  Created By: Sunil jadhav
  Created Date: 04 Nov 2022
  Description: Get Current hireing Count in SourceAbled system
*/
AS  
	

	
	         SELECT RM.RequirementID,
			        RST.StatusID ,
					PositionsOpened,
					CAST(RD.CreatedDate AS DATE) AS ActionTakenDate,
					RM.ClientID ,
					ReqLocation.CityID
             FROM dbo.RequirementMaster RM WITH (NOLOCK)
                  INNER JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RM.RequirementID = RST.RequirementID
                                                                       --AND RST.StatusID = 17
                  INNER JOIN RequirementDates RD WITH (NOLOCK) ON RM.RequirementID = RD.RequirementID
                  LEFT JOIN vw_RequirementLocation AS ReqLocation WITH (NOLOCK) ON ReqLocation.RequirementID = RM.RequirementID
				  WHERE   RST.StatusID<>7

GO

