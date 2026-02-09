




CREATE VIEW [dbo].[vw_CandidatePortalV1]
AS

--;WITH AA as (		
SELECT  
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
           THEN CONCAT('SP / ', Isnull(PNM.PortalNameText, '-'))
           ELSE ISNULL(PNM.PortalNameText, '-')
       END AS PortalNameText,
	   CASE
           WHEN ISNULL(RD.ReOpenDate, RM.CreatedDate) < CM.CreatedDate
           THEN Isnull(PNM.PortalNameText,'-')
           ELSE  ''
       END AS PortalNameText1,
	   0 BillRate,
	   0 PayRate,
	   Clu.ClubName,
	   NULL EmploymentExpectedEndDate,
	   0 TenureDays,
	   ISNULL(RD.ReOpenDate, RM.CreatedDate) as RequirementCreatedDate , 
	    CM.CreatedDate	CandidateCreatedDate,
		ZM.Latitude,
		ZM.Longitude,
		CTM.CityName
FROM CandidateMaster CM WITH (NOLOCK)
     INNER JOIN Selection S WITH (NOLOCK) ON S.CandidateID = CM.CandidateID
     LEFT JOIN CandidatePortal CP WITH (NOLOCK) ON cm.CandidateID = CP.CandidateID
     LEFT JOIN PortalNameMaster PNM WITH (NOLOCK) ON PNM.PortalNameID = CP.PortalNameID
     INNER JOIN MultipleSelection MS WITH (NOLOCK) ON S.SelectionID = MS.SelectionID
     INNER JOIN RequirementMaster RM WITH (NOLOCK) ON RM.RequirementID = S.RequirementID
     INNER JOIN RequirementDates RD WITH (NOLOCK) ON RM.RequirementID = RD.RequirementID
	 LEFT JOIN SubmissionTxn SBT WITH (NOLOCK) ON SBT.MultipleSelectionID = MS.MultipleSelectionID
	 LEFT JOIN SubmissionMaster SBM WITH (NOLOCK) ON SBT.SubmissionID = SBM.SubmissionID
	 LEFT JOIN  CAtegoryMaster CAT WITH(NOLOCK) ON RM.CategoryID = CAT.CategoryID
	 LEFT JOIN  ClubMaster CLu WITH(NOLOCK) ON CAT.ClubID = CLu.ClubID
	 Left Join CandidateContactTxn CCT WITH (NOLOCK)  on CM.CandidateID = CCT.CandidateID
					 Left Join AddressMaster AM WITH (NOLOCK)  on AM.AddressID = CCT.AddressID
					 LEft JOIN ZIPCodeMaster ZM WITH (NOLOCK) on ZM.ZIPCodeID = Am.ZIPCodeID
					 Left Join CityMaster CTM WITH (NOLOCK) on CTM.CityID = Zm.CityID
					 LEft JOIN StateMaster SM WITH (NOLOCK) on SM.StateID = CTM.StateID
WHERE MS.ActionTaken in (3,5) AND Ms.CompanyID = 1
	AND Year(MS.ActionTakenDate) > 2018
					AND RM.ClientID <> 110 
					AND NOT EXISTS(Select 1 from CandidateReferral CR  WITH(NOLOCK) Where CM.CandidateID = CR.CandidateID) 
					AND ((MS.ActionTaken = 3 AND SBM.SubmissionStatus = 2) OR (MS.ActionTaken = 5 AND (MS.ActionTaken NOT IN (8,9,10))))
					AND PNM.PortalNameID <> 33
 
 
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
           THEN CONCAT('SP / ', Isnull(PNM.PortalNameText, '-'))
           ELSE ISNULL(PNM.PortalNameText, '-')
       END AS PortalNameText,
	   CASE
           WHEN ISNULL(RD.ReOpenDate, RM.CreatedDate) < CM.CreatedDate
           THEN Isnull(PNM.PortalNameText,'-')
           ELSE  ''
       END AS PortalNameText1 
	   --,HSM.HiringStatusID
	   ,0 BillRate,
	   0 PayRate,
	   Clu.ClubName,
	   NULL EmploymentExpectedEndDate,
	   0 TenureDays,
	   ISNULL(RD.ReOpenDate, RM.CreatedDate) as RequirementCreatedDate , 
	    CM.CreatedDate	CandidateCreatedDate,
		ZM.Latitude,
		ZM.Longitude,
		CTM.CityName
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
	LEFT JOIN  CAtegoryMaster CAT WITH(NOLOCK) ON RM.CategoryID = CAT.CategoryID
	LEFT JOIN  ClubMaster CLu WITH(NOLOCK) ON CAT.ClubID = CLu.ClubID
	 Left Join CandidateContactTxn CCT WITH (NOLOCK)  on CM.CandidateID = CCT.CandidateID
					 Left Join AddressMaster AM WITH (NOLOCK)  on AM.AddressID = CCT.AddressID
					 LEft JOIN ZIPCodeMaster ZM WITH (NOLOCK) on ZM.ZIPCodeID = Am.ZIPCodeID
					 Left Join CityMaster CTM WITH (NOLOCK) on CTM.CityID = Zm.CityID
					 LEft JOIN StateMaster SM WITH (NOLOCK) on SM.StateID = CTM.StateID
WHERE MS.ActionTaken = 7 AND HSM.HiringStatusID in (1,2,3) AND Ms.CompanyID = 1
					AND Year(MS.ActionTakenDate) > 2018
					AND RM.ClientID<>110 
					AND NOT EXISTS(Select 1 from CandidateReferral CR  WITH(NOLOCK) Where CM.CandidateID = CR.CandidateID) 
					AND PNM.PortalNameID <> 33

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
           THEN CONCAT('SP / ', Isnull(PNM.PortalNameText, '-'))
           ELSE ISNULL(PNM.PortalNameText, '-')
       END AS PortalNameText,
	   CASE
           WHEN ISNULL(RD.ReOpenDate, RM.CreatedDate) < CM.CreatedDate
           THEN Isnull(PNM.PortalNameText,'-')
           ELSE  ''
       END AS PortalNameText1 ,
	   CASE WHEN e.PayrateTypeid =5 then  E.BillRate/(21*12*8)
			WHEN e.PayrateTypeid =4 then  E.BillRate/(21*8)
			WHEN e.PayrateTypeid =3 then  E.BillRate/(10*8)
			WHEN e.PayrateTypeid =2 then  E.BillRate/(5*8)
			else
			E.BillRate END	as BillRate,
	  CASE WHEN e.PayrateTypeid =5 then  E.PayRate/(21*12*8)
			WHEN e.PayrateTypeid =4 then  E.PayRate/(21*8)
			WHEN e.PayrateTypeid =3 then  E.PayRate/(10*8)
			WHEN e.PayrateTypeid =2 then  E.PayRate/(5*8)
			else
			E.PayRate END	as PayRate,
	   Clu.ClubName,
	   a.EmploymentExpectedEndDate,
	   Datediff(day, isnull( E.EmploymentStartDate,oam.OfferAcceptedStartDate),a.EmploymentExpectedEndDate) TenureDays,
	   ISNULL(RD.ReOpenDate, RM.CreatedDate) as RequirementCreatedDate , 
	    CM.CreatedDate	CandidateCreatedDate,
		ZM.Latitude,
		ZM.Longitude,
		CTM.CityName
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
	LEFT JOIN  CAtegoryMaster CAT WITH(NOLOCK) ON RM.CategoryID = CAT.CategoryID
	LEFT JOIN  ClubMaster CLu WITH(NOLOCK) ON CAT.ClubID = CLu.ClubID
	LEFT OUTER JOIN (
				SELECT EmploymentOATXNID,EmploymentExpectedEndDate,
				RANK() OVER (PARTITION BY EmploymentOATXNID ORDER BY ModifiedDate desc) destrank
				FROM EmploymentEnd 				
					) a ON a.EmploymentOATXNID = EOATXN.EmploymentOATXNID	AND destrank=1
	 Left Join CandidateContactTxn CCT WITH (NOLOCK)  on CM.CandidateID = CCT.CandidateID
					 Left Join AddressMaster AM WITH (NOLOCK)  on AM.AddressID = CCT.AddressID
					 LEft JOIN ZIPCodeMaster ZM WITH (NOLOCK) on ZM.ZIPCodeID = Am.ZIPCodeID
					 Left Join CityMaster CTM WITH (NOLOCK) on CTM.CityID = Zm.CityID
					 LEft JOIN StateMaster SM WITH (NOLOCK) on SM.StateID = CTM.StateID
WHERE MS.ActionTaken = 7 and HSM.HiringStatusID = 2 and 
		S.CompanyID=1
					AND OAM.HiringStatusID = 2
					AND Year(isnull( E.EmploymentStartDate,oam.OfferAcceptedStartDate)) > 2018
					AND RM.ClientID <> 110
					AND NOT EXISTS(Select 1 from CandidateReferral CR  WITH(NOLOCK) Where CM.CandidateID = CR.CandidateID) 
					AND PNM.PortalNameID <> 33

  
	    
UNION ALL

 
 SELECT DISTINCT
       'Referral' AS 'Source',
       CASE WHEN MS.ActionTaken = 3 AND SBM.SubmissionStatus = 2  
			 THEN '1) Submission'
		  WHEN MS.ActionTaken = 5 AND (MS.ActionTaken NOT IN (8,9,10))
			 THEN '2) Interview' 
		END AS 'Mode',
       CM.CandidateID,
       Ms.ActionTakenDate AS ProfileUpdatedOn,
       ISNULL(CR.ReferredName,'-') AS PortalNameText,
       CR.ReferredName AS PortalNameText1,
	   0 BillRate,
	   0 PayRate, 
	   Clu.ClubName, 
	   NULL EmploymentExpectedEndDate,
	   0 TenureDays,
	   ISNULL(RD.ReOpenDate, RM.CreatedDate) as RequirementCreatedDate , 
	    CM.CreatedDate	CandidateCreatedDate ,
		ZM.Latitude,
		ZM.Longitude,
		CTM.CityName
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
	LEFT JOIN  CAtegoryMaster CAT WITH(NOLOCK) ON RM.CategoryID = CAT.CategoryID
	LEFT JOIN  ClubMaster CLu WITH(NOLOCK) ON CAT.ClubID = CLu.ClubID
	 Left Join CandidateContactTxn CCT WITH (NOLOCK)  on CM.CandidateID = CCT.CandidateID
					 Left Join AddressMaster AM WITH (NOLOCK)  on AM.AddressID = CCT.AddressID
					 LEft JOIN ZIPCodeMaster ZM WITH (NOLOCK) on ZM.ZIPCodeID = Am.ZIPCodeID
					 Left Join CityMaster CTM WITH (NOLOCK) on CTM.CityID = Zm.CityID
					 LEft JOIN StateMaster SM WITH (NOLOCK) on SM.StateID = CTM.StateID
WHERE MS.ActionTaken in (3,5) AND Ms.CompanyID = 1
	AND Year(MS.ActionTakenDate) > 2018
	AND RM.ClientID<>110
	AND ((MS.ActionTaken = 3 AND SBM.SubmissionStatus = 2) OR (MS.ActionTaken = 5 AND (MS.ActionTaken NOT IN (8,9,10))))  
					AND PNM.PortalNameID <> 33
 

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
           THEN CONCAT('SP / ', Isnull(PNM.PortalNameText, '-'))
           ELSE ISNULL(PNM.PortalNameText, '-')
       END AS PortalNameText,
	   CASE
           WHEN ISNULL(RD.ReOpenDate, RM.CreatedDate) < CM.CreatedDate
           THEN Isnull(PNM.PortalNameText,'-')
           ELSE  ''
       END AS PortalNameText1,
	   0 BillRate,
	   0 PayRate,  
	   --,HSM.HiringStatusID
	   Clu.ClubName,
	   NULL EmploymentExpectedEndDate,
	   0 TenureDays,
	   ISNULL(RD.ReOpenDate, RM.CreatedDate) as RequirementCreatedDate , 
	    CM.CreatedDate	CandidateCreatedDate,
		ZM.Latitude,
		ZM.Longitude,
		CTM.CityName 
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
	LEFT JOIN  CAtegoryMaster CAT WITH(NOLOCK) ON RM.CategoryID = CAT.CategoryID
	LEFT JOIN  ClubMaster CLu WITH(NOLOCK) ON CAT.ClubID = CLu.ClubID
	 Left Join CandidateContactTxn CCT WITH (NOLOCK)  on CM.CandidateID = CCT.CandidateID
					 Left Join AddressMaster AM WITH (NOLOCK)  on AM.AddressID = CCT.AddressID
					 LEft JOIN ZIPCodeMaster ZM WITH (NOLOCK) on ZM.ZIPCodeID = Am.ZIPCodeID
					 Left Join CityMaster CTM WITH (NOLOCK) on CTM.CityID = Zm.CityID
					 LEft JOIN StateMaster SM WITH (NOLOCK) on SM.StateID = CTM.StateID
WHERE MS.ActionTaken = 7 AND HSM.HiringStatusID in (1,2,3) AND Ms.CompanyID = 1
					AND Year(MS.ActionTakenDate)>2018
					AND RM.ClientID<>110 
					AND PNM.PortalNameID <> 33
					 

 UNION ALL

 
 SELECT DISTINCT
       'Referral' AS 'Source',
        '4) Hired' AS 'Mode',
       CM.CandidateID,
       isnull( E.EmploymentStartDate,oam.OfferAcceptedStartDate) AS ProfileUpdatedOn,
       ISNULL(CR.ReferredName,'-') AS PortalNameText,
       CR.ReferredName AS PortalNameText1,
	   CASE WHEN e.PayrateTypeid =5 then  E.BillRate/(21*12*8)
			WHEN e.PayrateTypeid =4 then  E.BillRate/(21*8)
			WHEN e.PayrateTypeid =3 then  E.BillRate/(10*8)
			WHEN e.PayrateTypeid =2 then  E.BillRate/(5*8)
			else
			E.BillRate END	as BillRate,
	  CASE WHEN e.PayrateTypeid =5 then  E.PayRate/(21*12*8)
			WHEN e.PayrateTypeid =4 then  E.PayRate/(21*8)
			WHEN e.PayrateTypeid =3 then  E.PayRate/(10*8)
			WHEN e.PayrateTypeid =2 then  E.PayRate/(5*8)
			else
			E.PayRate END	as PayRate,
	   Clu.ClubName,
	   a.EmploymentExpectedEndDate,
	   Datediff(day, isnull( E.EmploymentStartDate,oam.OfferAcceptedStartDate),a.EmploymentExpectedEndDate) TenureDays,
	   ISNULL(RD.ReOpenDate, RM.CreatedDate) as RequirementCreatedDate , 
	    CM.CreatedDate	CandidateCreatedDate,
		ZM.Latitude,
		ZM.Longitude,
		CTM.CityName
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
	LEFT JOIN  CAtegoryMaster CAT WITH(NOLOCK) ON RM.CategoryID = CAT.CategoryID
	LEFT JOIN  ClubMaster CLu WITH(NOLOCK) ON CAT.ClubID = CLu.ClubID
	LEFT OUTER JOIN (
				SELECT EmploymentOATXNID,EmploymentExpectedEndDate,
				RANK() OVER (PARTITION BY EmploymentOATXNID ORDER BY ModifiedDate desc) destrank
				FROM EmploymentEnd 				
					) a ON a.EmploymentOATXNID = EOATXN.EmploymentOATXNID	AND destrank=1
	 Left Join CandidateContactTxn CCT WITH (NOLOCK)  on CM.CandidateID = CCT.CandidateID
					 Left Join AddressMaster AM WITH (NOLOCK)  on AM.AddressID = CCT.AddressID
					 LEft JOIN ZIPCodeMaster ZM WITH (NOLOCK) on ZM.ZIPCodeID = Am.ZIPCodeID
					 Left Join CityMaster CTM WITH (NOLOCK) on CTM.CityID = Zm.CityID
					 LEft JOIN StateMaster SM WITH (NOLOCK) on SM.StateID = CTM.StateID

WHERE MS.ActionTaken = 7 and HSM.HiringStatusID = 2 and 
		S.CompanyID=1
					AND OAM.HiringStatusID = 2
					AND Year(isnull( E.EmploymentStartDate,oam.OfferAcceptedStartDate)) > 2018
					AND RM.ClientID <> 110
					AND PNM.PortalNameID <> 33

UNION ALL

---------------- Job Fairs/Events (ZoomInfo) Portal

SELECT  
	  'Job Fairs/Events' AS 'Source',	  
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
           THEN CONCAT('SP / ', Isnull(PNM.PortalNameText, '-'))
           ELSE ISNULL(PNM.PortalNameText, '-')
       END AS PortalNameText,
	   CASE
           WHEN ISNULL(RD.ReOpenDate, RM.CreatedDate) < CM.CreatedDate
           THEN Isnull(PNM.PortalNameText,'-')
           ELSE  ''
       END AS PortalNameText1,
	   0 BillRate,
	   0 PayRate,
	   Clu.ClubName,
	   NULL EmploymentExpectedEndDate,
	   0 TenureDays,
	   ISNULL(RD.ReOpenDate, RM.CreatedDate) as RequirementCreatedDate , 
	    CM.CreatedDate	CandidateCreatedDate,
		ZM.Latitude,
		ZM.Longitude,
		CTM.CityName
FROM CandidateMaster CM WITH (NOLOCK)
     INNER JOIN Selection S WITH (NOLOCK) ON S.CandidateID = CM.CandidateID
     LEFT JOIN CandidatePortal CP WITH (NOLOCK) ON cm.CandidateID = CP.CandidateID
     LEFT JOIN PortalNameMaster PNM WITH (NOLOCK) ON PNM.PortalNameID = CP.PortalNameID
     INNER JOIN MultipleSelection MS WITH (NOLOCK) ON S.SelectionID = MS.SelectionID
     INNER JOIN RequirementMaster RM WITH (NOLOCK) ON RM.RequirementID = S.RequirementID
     INNER JOIN RequirementDates RD WITH (NOLOCK) ON RM.RequirementID = RD.RequirementID
	 LEFT JOIN SubmissionTxn SBT WITH (NOLOCK) ON SBT.MultipleSelectionID = MS.MultipleSelectionID
	 LEFT JOIN SubmissionMaster SBM WITH (NOLOCK) ON SBT.SubmissionID = SBM.SubmissionID
	 LEFT JOIN  CAtegoryMaster CAT WITH(NOLOCK) ON RM.CategoryID = CAT.CategoryID
	 LEFT JOIN  ClubMaster CLu WITH(NOLOCK) ON CAT.ClubID = CLu.ClubID
	 Left Join CandidateContactTxn CCT WITH (NOLOCK)  on CM.CandidateID = CCT.CandidateID
					 Left Join AddressMaster AM WITH (NOLOCK)  on AM.AddressID = CCT.AddressID
					 LEft JOIN ZIPCodeMaster ZM WITH (NOLOCK) on ZM.ZIPCodeID = Am.ZIPCodeID
					 Left Join CityMaster CTM WITH (NOLOCK) on CTM.CityID = Zm.CityID
					 LEft JOIN StateMaster SM WITH (NOLOCK) on SM.StateID = CTM.StateID
WHERE MS.ActionTaken in (3,5) AND Ms.CompanyID = 1
	AND Year(MS.ActionTakenDate) > 2018
					AND RM.ClientID <> 110 
					AND NOT EXISTS(Select 1 from CandidateReferral CR  WITH(NOLOCK) Where CM.CandidateID = CR.CandidateID) 
		AND 
		((MS.ActionTaken = 3 AND SBM.SubmissionStatus = 2) OR (MS.ActionTaken = 5 AND (MS.ActionTaken NOT IN (8,9,10))))
					AND PNM.PortalNameID = 33
 
 
 UNION ALL 
 SELECT DISTINCT 
	  	  'Job Fairs/Events' AS 'Source',	  
       CASE 
		  WHEN MS.ActionTaken = 7 AND HSM.HiringStatusID in (1,2,3) 
			 THEN '3) Offer Accepted'
	   END AS 'Mode',
       CM.CandidateID,
       Ms.ActionTakenDate AS ProfileUpdatedOn
	   ,
       CASE
           WHEN ISNULL(RD.ReOpenDate, RM.CreatedDate) > CM.CreatedDate
           THEN CONCAT('SP / ', Isnull(PNM.PortalNameText, '-'))
           ELSE ISNULL(PNM.PortalNameText, '-')
       END AS PortalNameText,
	   CASE
           WHEN ISNULL(RD.ReOpenDate, RM.CreatedDate) < CM.CreatedDate
           THEN Isnull(PNM.PortalNameText,'-')
           ELSE  ''
       END AS PortalNameText1 
	   --,HSM.HiringStatusID
	   ,0 BillRate,
	   0 PayRate,
	   Clu.ClubName,
	   NULL EmploymentExpectedEndDate,
	   0 TenureDays,
	   ISNULL(RD.ReOpenDate, RM.CreatedDate) as RequirementCreatedDate , 
	    CM.CreatedDate	CandidateCreatedDate,
		ZM.Latitude,
		ZM.Longitude,
		CTM.CityName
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
	LEFT JOIN  CAtegoryMaster CAT WITH(NOLOCK) ON RM.CategoryID = CAT.CategoryID
	LEFT JOIN  ClubMaster CLu WITH(NOLOCK) ON CAT.ClubID = CLu.ClubID
	 Left Join CandidateContactTxn CCT WITH (NOLOCK)  on CM.CandidateID = CCT.CandidateID
					 Left Join AddressMaster AM WITH (NOLOCK)  on AM.AddressID = CCT.AddressID
					 LEft JOIN ZIPCodeMaster ZM WITH (NOLOCK) on ZM.ZIPCodeID = Am.ZIPCodeID
					 Left Join CityMaster CTM WITH (NOLOCK) on CTM.CityID = Zm.CityID
					 LEft JOIN StateMaster SM WITH (NOLOCK) on SM.StateID = CTM.StateID
WHERE MS.ActionTaken = 7 AND HSM.HiringStatusID in (1,2,3) AND Ms.CompanyID = 1
					AND Year(MS.ActionTakenDate) > 2018
					AND RM.ClientID<>110 
					AND NOT EXISTS(Select 1 from CandidateReferral CR  WITH(NOLOCK) Where CM.CandidateID = CR.CandidateID) 
					AND PNM.PortalNameID = 33

UNION ALL

 SELECT DISTINCT 
     	  'Job Fairs/Events' AS 'Source',	  
        '4) Hired' AS 'Mode',
       CM.CandidateID,
       isnull( E.EmploymentStartDate,oam.OfferAcceptedStartDate) AS ProfileUpdatedOn,
       CASE
           WHEN ISNULL(RD.ReOpenDate, RM.CreatedDate) > CM.CreatedDate
           THEN CONCAT('SP / ', Isnull(PNM.PortalNameText, '-'))
           ELSE ISNULL(PNM.PortalNameText, '-')
       END AS PortalNameText,
	   CASE
           WHEN ISNULL(RD.ReOpenDate, RM.CreatedDate) < CM.CreatedDate
           THEN Isnull(PNM.PortalNameText,'-')
           ELSE  ''
       END AS PortalNameText1 ,
	   CASE WHEN e.PayrateTypeid =5 then  E.BillRate/(21*12*8)
			WHEN e.PayrateTypeid =4 then  E.BillRate/(21*8)
			WHEN e.PayrateTypeid =3 then  E.BillRate/(10*8)
			WHEN e.PayrateTypeid =2 then  E.BillRate/(5*8)
			else
			E.BillRate END	as BillRate,
	  CASE WHEN e.PayrateTypeid =5 then  E.PayRate/(21*12*8)
			WHEN e.PayrateTypeid =4 then  E.PayRate/(21*8)
			WHEN e.PayrateTypeid =3 then  E.PayRate/(10*8)
			WHEN e.PayrateTypeid =2 then  E.PayRate/(5*8)
			else
			E.PayRate END	as PayRate,
	   Clu.ClubName,
	   a.EmploymentExpectedEndDate,
	   Datediff(day, isnull( E.EmploymentStartDate,oam.OfferAcceptedStartDate),a.EmploymentExpectedEndDate) TenureDays,
	   ISNULL(RD.ReOpenDate, RM.CreatedDate) as RequirementCreatedDate , 
	    CM.CreatedDate	CandidateCreatedDate,
		ZM.Latitude,
		ZM.Longitude,
		CTM.CityName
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
	LEFT JOIN  CAtegoryMaster CAT WITH(NOLOCK) ON RM.CategoryID = CAT.CategoryID
	LEFT JOIN  ClubMaster CLu WITH(NOLOCK) ON CAT.ClubID = CLu.ClubID
	LEFT OUTER JOIN (
				SELECT EmploymentOATXNID,EmploymentExpectedEndDate,
				RANK() OVER (PARTITION BY EmploymentOATXNID ORDER BY ModifiedDate desc) destrank
				FROM EmploymentEnd 				
					) a ON a.EmploymentOATXNID = EOATXN.EmploymentOATXNID	AND destrank=1
	 Left Join CandidateContactTxn CCT WITH (NOLOCK)  on CM.CandidateID = CCT.CandidateID
					 Left Join AddressMaster AM WITH (NOLOCK)  on AM.AddressID = CCT.AddressID
					 LEft JOIN ZIPCodeMaster ZM WITH (NOLOCK) on ZM.ZIPCodeID = Am.ZIPCodeID
					 Left Join CityMaster CTM WITH (NOLOCK) on CTM.CityID = Zm.CityID
					 LEft JOIN StateMaster SM WITH (NOLOCK) on SM.StateID = CTM.StateID
WHERE MS.ActionTaken = 7 and HSM.HiringStatusID = 2 and 
		S.CompanyID=1
					AND OAM.HiringStatusID = 2
					AND Year(isnull( E.EmploymentStartDate,oam.OfferAcceptedStartDate)) > 2018
					AND RM.ClientID <> 110
					AND NOT EXISTS(Select 1 from CandidateReferral CR  WITH(NOLOCK) Where CM.CandidateID = CR.CandidateID) 
					AND PNM.PortalNameID = 33





--)
--Select Mode, Count(1) TotalCnt, Count(Distinct CandidateID) DisCount from AA 
--where ProfileUpdatedOn	BETWEEN  '2021-09-01' AND '2021-09-25' group by Mode

GO

