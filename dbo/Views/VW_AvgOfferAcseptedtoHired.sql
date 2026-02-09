CREATE VIEW [dbo].[VW_AvgOfferAcseptedtoHired]
/*
  Created By: Sunil jadhav
  Created Date: 04 Nov 2022
  Description: Get Current hireing Count in SourceAbled system
*/
AS 


SELECT s.SelectionID,
                             MS.MultipleSelectionID,
                             MS.ActionTaken,
                             MS.ActionTakenDate AS MSOfferAcceptactionTaken,
                             OAM.OfferAcceptedStartDate,
                             M.[EmploymentStartDate],
                             M.CreatedDate,
							  OAM.HiringStatusID ,
							  ss.ActionID,
							  RM.ClientID ,
							  S.CompanyID,
							  RM.RequirementID,
							  RST.StatusID ,
							   CAST (ISNULL(oam.ModifiedDate, oam.CreatedDate) AS DATE ) AS MCreatedDate,
							  CAST(ISNULL(M.EmploymentStartDate, oam.OfferAcceptedStartDate) AS DATE) AS  ACtionTakenDate,
                             1 + DATEDIFF(day, MS.ActionTakenDate, ISNULL(M.[EmploymentStartDate], OAM.OfferAcceptedStartDate)) DaysDiff
                      FROM dbo.Selection AS S WITH (NOLOCK)
                           INNER JOIN dbo.SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = S.SelectionID
                           INNER JOIN dbo.MultipleSelection AS MS WITH (NOLOCK) ON S.SelectionID = MS.SelectionID
                           INNER JOIN DBO.RequirementMaster RM WITH (NOLOCK) ON S.RequirementID = RM.RequirementID
                           INNER JOIN dbo.OfferAcceptedTxn AS OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID
                           INNER JOIN dbo.OfferAcceptedMaster AS OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID
                           INNER JOIN EmploymentOfferAcceptedTXN AS EOAT WITH (NOLOCK) ON EOAT.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID
                           INNER JOIN [dbo].[Employment] M WITH (NOLOCK) ON M.EmploymentOATXNID = EOAT.EmploymentOATXNID
                           INNER JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RM.RequirementID = RST.RequirementID

                      WHERE Ms.actionTaken = 7
					        AND RST.StatusID <> 7

GO

