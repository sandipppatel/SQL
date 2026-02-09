
CREATE VIEW [dbo].[Vw_InProgress]
/*
  Created By: Sunil jadhav
  Created Date: 14 Nov 2022
  Description: Get Current hireing Count in SourceAbled system
*/
AS 



         SELECT
		          S.SelectionID,MS.MultipleSelectionID,S.CandidateID
                 ,RM.RequirementID,SS.ActionID ,
                    MS.ActionTaken ,
                    OAM.HiringStatusID,EPSD.EmploymentProjectStatusMasterID,RM.CompanyID,RM.ClientID
					,RST.StatusID ,
					EOATXN.EmploymentOATXNID
					,CAST(ISNULL(E.EmploymentStartDate, oam.OfferAcceptedStartDate) AS DATE) AS  ACtionTakenDate
             FROM MultipleSelection MS WITH (NOLOCK)
                  INNER JOIN SingleSelection SS WITH (NOLOCK) ON ss.SelectionID = Ms.SelectionID
                  INNER JOIN Selection S WITH (NOLOCK) ON S.SelectionID = Ms.SelectionID
                  INNER JOIN DBO.RequirementMaster RM WITH (NOLOCK) ON S.RequirementID = RM.RequirementID
                  INNER JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RM.RequirementID = RST.RequirementID
				   INNER JOIN CandidateMaster CM WITH (NOLOCK) ON CM.CandidateID = s.CandidateID
                  INNER JOIN OfferAcceptedTxn AS OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID
                  INNER JOIN OfferAcceptedMaster AS OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID
                  LEFT JOIN EmploymentOfferAcceptedTXN EOATXN WITH (NOLOCK) ON EOATXN.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID
                  LEFT OUTER JOIN EmploymentProjectStatusDetail EPSD WITH (NOLOCK) ON EPSD.EmploymentOATXNID = EOATXN.EmploymentOATXNID
                  LEFT OUTER JOIN Employment E WITH (NOLOCK) ON EOATXN.EmploymentOATXNID = E.EmploymentOATXNID
				  LEFT OUTER JOIN
				  (
					SELECT EmploymentOATXNID,
                        EmploymentExpectedEndDate AS EEDate,
                        ROW_NUMBER() OVER(PARTITION BY EmploymentOATXNID ORDER BY ModifiedDate DESC) destrank
						FROM EmploymentEnd
				  ) enddate ON enddate.EmploymentOATXNID = EOATXN.EmploymentOATXNID
                    AND enddate.destrank = 1 
			WHERE SS.ActionID = 7
                   AND Ms.actionTaken = 7
                   AND OAM.HiringStatusID IN (1)
				    AND RST.StatusID <> 7

GO

