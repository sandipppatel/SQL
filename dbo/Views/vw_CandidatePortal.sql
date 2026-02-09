
CREATE VIEW [dbo].[vw_CandidatePortal]
AS

--;WITH AA as (
SELECT DISTINCT 
	  CASE
           WHEN ISNULL(RD.ReOpenDate, RM.CreatedDate) > CM.CreatedDate
           THEN  'SourcePros' 
           ELSE 'Portal'
       END AS 'Source',
       CASE WHEN MS.ActionTaken = 3 AND SBM.SubmissionStatus = 2  
			 THEN '1) Submission'
		  WHEN MS.ActionTaken = 5 AND (MS.ActionTaken NOT IN (8,9,10))
			 THEN '2) Interview' 
		END AS 'Mode',
       CM.CandidateID,
       Ms.ActionTakenDate AS ProfileUpdatedOn
	   ,
       CASE
           WHEN ISNULL(RD.ReOpenDate, RM.CreatedDate) > CM.CreatedDate
           THEN CONCAT('SourcePros / ', Isnull(PNM.PortalNameText, '-'))
           ELSE ISNULL(PNM.PortalNameText, '-')
       END AS PortalNameText,
	   CASE
           WHEN ISNULL(RD.ReOpenDate, RM.CreatedDate) < CM.CreatedDate
           THEN Isnull(PNM.PortalNameText,'-')
           ELSE  ''
       END AS PortalNameText1 
FROM CandidateMaster CM WITH (NOLOCK)
     INNER JOIN Selection S WITH (NOLOCK) ON S.CandidateID = CM.CandidateID
     LEFT JOIN CandidatePortal CP WITH (NOLOCK) ON cm.CandidateID = CP.CandidateID
     LEFT JOIN PortalNameMaster PNM WITH (NOLOCK) ON PNM.PortalNameID = CP.PortalNameID
     INNER JOIN MultipleSelection MS WITH (NOLOCK) ON S.SelectionID = MS.SelectionID
     INNER JOIN RequirementMaster RM WITH (NOLOCK) ON RM.RequirementID = S.RequirementID
     INNER JOIN RequirementDates RD WITH (NOLOCK) ON RM.RequirementID = RD.RequirementID
	 LEFT JOIN SubmissionTxn SBT WITH (NOLOCK) ON SBT.MultipleSelectionID = MS.MultipleSelectionID
	 LEFT JOIN SubmissionMaster SBM WITH (NOLOCK) ON SBT.SubmissionID = SBM.SubmissionID
WHERE MS.ActionTaken in (3,5) AND Ms.CompanyID = 1
					--AND MS.ActionTakenDate	BETWEEN  '2021-09-01' AND '2021-09-25'
					AND RM.ClientID<>110 
					AND NOT EXISTS(Select 1 from CandidateReferral CR  WITH(NOLOCK) Where CM.CandidateID = CR.CandidateID) 

 UNION ALL 
 SELECT DISTINCT 
	  CASE
           WHEN ISNULL(RD.ReOpenDate, RM.CreatedDate) > CM.CreatedDate
           THEN  'SourcePros' 
           ELSE 'Portal'
       END AS 'Source',
       CASE 
		  WHEN MS.ActionTaken = 7 AND HSM.HiringStatusID in (1,2,3) 
			 THEN '3) Offer Accepted'
	   END AS 'Mode',
       CM.CandidateID,
       Ms.ActionTakenDate AS ProfileUpdatedOn
	   ,
       CASE
           WHEN ISNULL(RD.ReOpenDate, RM.CreatedDate) > CM.CreatedDate
           THEN CONCAT('SourcePros / ', Isnull(PNM.PortalNameText, '-'))
           ELSE ISNULL(PNM.PortalNameText, '-')
       END AS PortalNameText,
	   CASE
           WHEN ISNULL(RD.ReOpenDate, RM.CreatedDate) < CM.CreatedDate
           THEN Isnull(PNM.PortalNameText,'-')
           ELSE  ''
       END AS PortalNameText1 
	   --,HSM.HiringStatusID
FROM CandidateMaster CM WITH (NOLOCK)
     INNER JOIN Selection S WITH (NOLOCK) ON S.CandidateID = CM.CandidateID
     LEFT JOIN CandidatePortal CP WITH (NOLOCK) ON cm.CandidateID = CP.CandidateID
     LEFT JOIN PortalNameMaster PNM WITH (NOLOCK) ON PNM.PortalNameID = CP.PortalNameID
     INNER JOIN MultipleSelection MS WITH (NOLOCK) ON S.SelectionID = MS.SelectionID
     INNER JOIN RequirementMaster RM WITH (NOLOCK) ON RM.RequirementID = S.RequirementID
     INNER JOIN RequirementDates RD WITH (NOLOCK) ON RM.RequirementID = RD.RequirementID
	 LEFT JOIN SubmissionTxn SBT WITH (NOLOCK) ON SBT.MultipleSelectionID = MS.MultipleSelectionID
	 LEFT JOIN SubmissionMaster SBM WITH (NOLOCK) ON SBT.SubmissionID = SBM.SubmissionID
	LEFT JOIN OfferAcceptedTXN OAT WITH (NOLOCK) ON MS.MultipleSelectionID = OAT.MultipleSelectionID
	LEFT JOIN OfferAcceptedMaster OAM WITH (NOLOCK) ON OAT.OfferAcceptedID = OAM.OfferAcceptedID
	LEFT JOIN HiringStatusMaster HSM WITH (NOLOCK) ON OAM.HiringStatusID = HSM.HiringStatusID
WHERE MS.ActionTaken = 7 AND HSM.HiringStatusID in (1,2,3) AND Ms.CompanyID = 1
					--AND MS.ActionTakenDate	BETWEEN  '2021-09-01' AND '2021-09-30'
					AND RM.ClientID<>110 
					AND NOT EXISTS(Select 1 from CandidateReferral CR  WITH(NOLOCK) Where CM.CandidateID = CR.CandidateID) 

UNION ALL

 SELECT DISTINCT 
       CASE
           WHEN ISNULL(RD.ReOpenDate, RM.CreatedDate) > CM.CreatedDate
           THEN  'SourcePros' 
           ELSE 'Portal'
		END AS 'Source',
        '4) Hired' AS 'Mode',
       CM.CandidateID,
       isnull( E.EmploymentStartDate,oam.OfferAcceptedStartDate) AS ProfileUpdatedOn,
       CASE
           WHEN ISNULL(RD.ReOpenDate, RM.CreatedDate) > CM.CreatedDate
           THEN CONCAT('SourcePros / ', Isnull(PNM.PortalNameText, '-'))
           ELSE ISNULL(PNM.PortalNameText, '-')
       END AS PortalNameText,
	   CASE
           WHEN ISNULL(RD.ReOpenDate, RM.CreatedDate) < CM.CreatedDate
           THEN Isnull(PNM.PortalNameText,'-')
           ELSE  ''
       END AS PortalNameText1 
FROM CandidateMaster CM WITH (NOLOCK)
     INNER JOIN Selection S WITH (NOLOCK) ON S.CandidateID = CM.CandidateID
     LEFT JOIN CandidatePortal CP WITH (NOLOCK) ON cm.CandidateID = CP.CandidateID
     LEFT JOIN PortalNameMaster PNM WITH (NOLOCK) ON PNM.PortalNameID = CP.PortalNameID
     INNER JOIN MultipleSelection MS WITH (NOLOCK) ON S.SelectionID = MS.SelectionID
     INNER JOIN RequirementMaster RM WITH (NOLOCK) ON RM.RequirementID = S.RequirementID
     INNER JOIN RequirementDates RD WITH (NOLOCK) ON RM.RequirementID = RD.RequirementID
	LEFT JOIN OfferAcceptedTXN OAT WITH (NOLOCK) ON MS.MultipleSelectionID = OAT.MultipleSelectionID
	LEFT JOIN OfferAcceptedMaster OAM WITH (NOLOCK) ON OAT.OfferAcceptedID = OAM.OfferAcceptedID
	LEFT JOIN HiringStatusMaster HSM WITH (NOLOCK) ON OAM.HiringStatusID = HSM.HiringStatusID
	INNER JOIN EmploymentOfferAcceptedTXN EOATXN WITH (NOLOCK) on EOATXN.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID
	LEFT JOIN Employment E  WITH (NOLOCK) on E.EmploymentOATXNID = EOATXN.EmploymentOATXNID
WHERE MS.ActionTaken = 7 and HSM.HiringStatusID = 2 and 
		S.CompanyID=1
					AND OAM.HiringStatusID = 2
					--AND isnull( E.EmploymentStartDate,oam.OfferAcceptedStartDate) BETWEEN  '2021-09-01' AND '2021-09-25'
					AND RM.ClientID <> 110
					AND NOT EXISTS(Select 1 from CandidateReferral CR  WITH(NOLOCK) Where CM.CandidateID = CR.CandidateID) 

  
	    
UNION ALL

 
 SELECT DISTINCT
       'Refferral' AS 'Source',
       CASE WHEN MS.ActionTaken = 3 AND SBM.SubmissionStatus = 2  
			 THEN '1) Submission'
		  WHEN MS.ActionTaken = 5 AND (MS.ActionTaken NOT IN (8,9,10))
			 THEN '2) Interview' 
		END AS 'Mode',
       CM.CandidateID,
       Ms.ActionTakenDate AS ProfileUpdatedOn,
       ISNULL(CR.ReferredName,'-') AS PortalNameText,
       CR.ReferredName AS PortalNameText1
FROM CandidateMaster CM WITH (NOLOCK)
     INNER JOIN Selection S WITH (NOLOCK) ON S.CandidateID = CM.CandidateID
     LEFT JOIN CandidatePortal CP WITH (NOLOCK) ON cm.CandidateID = CP.CandidateID
     LEFT JOIN PortalNameMaster PNM WITH (NOLOCK) ON PNM.PortalNameID = CP.PortalNameID
     INNER JOIN MultipleSelection MS WITH (NOLOCK) ON S.SelectionID = MS.SelectionID
     INNER JOIN RequirementMaster RM WITH (NOLOCK) ON RM.RequirementID = S.RequirementID
     INNER JOIN RequirementDates RD WITH (NOLOCK) ON RM.RequirementID = RD.RequirementID
	 LEFT JOIN SubmissionTxn SBT WITH (NOLOCK) ON SBT.MultipleSelectionID = MS.MultipleSelectionID
	 LEFT JOIN SubmissionMaster SBM WITH (NOLOCK) ON SBT.SubmissionID = SBM.SubmissionID
	 INNER JOIN CandidateReferral CR  WITH(NOLOCK) ON CM.CandidateID = CR.CandidateID
WHERE MS.ActionTaken in (3,5) AND Ms.CompanyID = 1
					--AND MS.ActionTakenDate	BETWEEN  '2021-09-01' AND '2021-09-25'
					AND RM.ClientID<>110  
 

 UNION ALL 
 SELECT DISTINCT 
	  CASE
           WHEN ISNULL(RD.ReOpenDate, RM.CreatedDate) > CM.CreatedDate
           THEN  'SourcePros' 
           ELSE 'Portal'
       END AS 'Source',
       CASE 
		  WHEN MS.ActionTaken = 7 AND HSM.HiringStatusID in (1,2,3) 
			 THEN '3) Offer Accepted'
	   END AS 'Mode',
       CM.CandidateID,
       Ms.ActionTakenDate AS ProfileUpdatedOn
	   ,
       CASE
           WHEN ISNULL(RD.ReOpenDate, RM.CreatedDate) > CM.CreatedDate
           THEN CONCAT('SourcePros / ', Isnull(PNM.PortalNameText, '-'))
           ELSE ISNULL(PNM.PortalNameText, '-')
       END AS PortalNameText,
	   CASE
           WHEN ISNULL(RD.ReOpenDate, RM.CreatedDate) < CM.CreatedDate
           THEN Isnull(PNM.PortalNameText,'-')
           ELSE  ''
       END AS PortalNameText1 
	   --,HSM.HiringStatusID
FROM CandidateMaster CM WITH (NOLOCK)
     INNER JOIN Selection S WITH (NOLOCK) ON S.CandidateID = CM.CandidateID
     LEFT JOIN CandidatePortal CP WITH (NOLOCK) ON cm.CandidateID = CP.CandidateID
     LEFT JOIN PortalNameMaster PNM WITH (NOLOCK) ON PNM.PortalNameID = CP.PortalNameID
     INNER JOIN MultipleSelection MS WITH (NOLOCK) ON S.SelectionID = MS.SelectionID
     INNER JOIN RequirementMaster RM WITH (NOLOCK) ON RM.RequirementID = S.RequirementID
     INNER JOIN RequirementDates RD WITH (NOLOCK) ON RM.RequirementID = RD.RequirementID
	 LEFT JOIN SubmissionTxn SBT WITH (NOLOCK) ON SBT.MultipleSelectionID = MS.MultipleSelectionID
	 LEFT JOIN SubmissionMaster SBM WITH (NOLOCK) ON SBT.SubmissionID = SBM.SubmissionID
	LEFT JOIN OfferAcceptedTXN OAT WITH (NOLOCK) ON MS.MultipleSelectionID = OAT.MultipleSelectionID
	LEFT JOIN OfferAcceptedMaster OAM WITH (NOLOCK) ON OAT.OfferAcceptedID = OAM.OfferAcceptedID
	LEFT JOIN HiringStatusMaster HSM WITH (NOLOCK) ON OAM.HiringStatusID = HSM.HiringStatusID
	 INNER JOIN CandidateReferral CR  WITH(NOLOCK) ON CM.CandidateID = CR.CandidateID
WHERE MS.ActionTaken = 7 AND HSM.HiringStatusID in (1,2,3) AND Ms.CompanyID = 1
					--AND MS.ActionTakenDate	BETWEEN  '2021-09-01' AND '2021-09-30'
					AND RM.ClientID<>110 
					 

 UNION ALL

 
 SELECT DISTINCT
       'Refferral' AS 'Source',
        '4) Hired' AS 'Mode',
       CM.CandidateID,
       isnull( E.EmploymentStartDate,oam.OfferAcceptedStartDate) AS ProfileUpdatedOn,
       ISNULL(CR.ReferredName,'-') AS PortalNameText,
       CR.ReferredName AS PortalNameText1
 FROM CandidateMaster CM WITH (NOLOCK)
     INNER JOIN Selection S WITH (NOLOCK) ON S.CandidateID = CM.CandidateID
     LEFT JOIN CandidatePortal CP WITH (NOLOCK) ON cm.CandidateID = CP.CandidateID
     LEFT JOIN PortalNameMaster PNM WITH (NOLOCK) ON PNM.PortalNameID = CP.PortalNameID
     INNER JOIN MultipleSelection MS WITH (NOLOCK) ON S.SelectionID = MS.SelectionID
     INNER JOIN RequirementMaster RM WITH (NOLOCK) ON RM.RequirementID = S.RequirementID
     INNER JOIN RequirementDates RD WITH (NOLOCK) ON RM.RequirementID = RD.RequirementID
	LEFT JOIN OfferAcceptedTXN OAT WITH (NOLOCK) ON MS.MultipleSelectionID = OAT.MultipleSelectionID
	LEFT JOIN OfferAcceptedMaster OAM WITH (NOLOCK) ON OAT.OfferAcceptedID = OAM.OfferAcceptedID
	LEFT JOIN HiringStatusMaster HSM WITH (NOLOCK) ON OAM.HiringStatusID = HSM.HiringStatusID
	INNER JOIN EmploymentOfferAcceptedTXN EOATXN WITH (NOLOCK) on EOATXN.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID
	LEFT JOIN Employment E  WITH (NOLOCK) on E.EmploymentOATXNID = EOATXN.EmploymentOATXNID
	INNER JOIN CandidateReferral CR  WITH(NOLOCK) ON CM.CandidateID = CR.CandidateID
WHERE MS.ActionTaken = 7 and HSM.HiringStatusID = 2 and 
		S.CompanyID=1
					AND OAM.HiringStatusID = 2
					--AND isnull( E.EmploymentStartDate,oam.OfferAcceptedStartDate) BETWEEN  '2021-09-01' AND '2021-09-25'
					AND RM.ClientID <> 110

--)
--Select Mode, Count(1) TotalCnt, Count(Distinct CandidateID) DisCount from AA 
--where ProfileUpdatedOn	BETWEEN  '2021-09-01' AND '2021-09-25' group by Mode

GO

