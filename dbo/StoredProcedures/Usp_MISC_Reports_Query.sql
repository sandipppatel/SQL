CREATE PROCEDURE [Usp_MISC_Reports_Query]
	
/*
Author		: Sandip
Created On	: 2018-Apr-26
Parameters	: EXEC  [dbo].[Usp_MISC_Reports_Query]				
*/

AS
     BEGIN
         BEGIN TRY
             
             SET NOCOUNT ON;
             

/*
Report 1:
Parameters:
•	Time period : Past three years 2014-01-01 to 2018-05-01
•	Clients: All clients
•	All interviews and hires (would like to know Missing names of hiring manager if any ) 

Display columns
•	Hiring Manager Name
•	Hiring Manager Location
•	Hiring Manager Contact Info
•	Rangam candidate (interviewed or placed)
•	Job Location 
*/
		  SELECT DISTINCT 
     ISNULL(CHM.ClientHiringManagerName,'-') 'Hiring Manager Name'
    --, ISNULL(AM.Address1,'-') 'Hiring Manager Address'
    , ISNULL(ZM.ZIPCode,'-') 'Hiring Manager Zipcode'
    , ISNULL(CHM.Email,'-') 'Hiring Manager EmailID'
    , ISNULL(CHM.Phone,'-') 'Hiring Manager Mobile'
    , s.CandidateID
    , CD.CandidateName
    , s.RequirementID
    , RM.RequirementCode AS 'Job Name'
    --, ISNULL(ram.Address1,'-')  AS 'Job Address'
    , RZM.ZIPCode AS 'Job Zipcode'
    , RCM.CityName AS 'Job CityLocation'
    , Ms.MultipleSelectionID
    , S.SelectionID
    , 'Interview' as 'Interview'
    , IM.InterviewDateTime
  
    , [Hiring Status Text] = 
    ISNULL((
	   Select HSM.HiringStatusText from MultipleSelection MSS WITH(NOLOCK) INNER JOIN 
		  OfferAcceptedTXN OAT WITH(NOLOCK) ON OAT.MultipleSelectionID = MSS.MultipleSelectionID  
			 INNER JOIN OfferAcceptedMaster OAM WITH(NOLOCK) ON  OAM.OfferAcceptedID = OAT.OfferAcceptedID		
			 INNER JOIN HiringStatusMaster HSM  WITH(NOLOCK) ON  OAM.HiringStatusID = HSM.HiringStatusID
		  WHERE MSS.SelectionID = S.SelectionID and MSS.ActionTaken = 7 		 
	   ),'-')
	     , [Hired Date] = ISNULL((
	   Select OAm.OfferAcceptedStartDate  from MultipleSelection MSS WITH(NOLOCK) INNER JOIN 
		  OfferAcceptedTXN OAT WITH(NOLOCK) ON OAT.MultipleSelectionID = MSS.MultipleSelectionID  
			 INNER JOIN OfferAcceptedMaster OAM WITH(NOLOCK) ON  OAM.OfferAcceptedID = OAT.OfferAcceptedID		
		  WHERE MSS.SelectionID = S.SelectionID and MSS.ActionTaken = 7 		 
	   ),'')

	, [Employment Status] =  ISNULL((
	   Select EPSM.EmploymentProjectStatusText from MultipleSelection MSS WITH(NOLOCK) INNER JOIN 
		  OfferAcceptedTXN OAT WITH(NOLOCK) ON OAT.MultipleSelectionID = MSS.MultipleSelectionID  
			 INNER JOIN OfferAcceptedMaster OAM WITH(NOLOCK) ON  OAM.OfferAcceptedID = OAT.OfferAcceptedID		
			 INNER JOIN HiringStatusMaster HSM  WITH(NOLOCK) ON  OAM.HiringStatusID = HSM.HiringStatusID
			 INNER JOIN EmploymentOfferAcceptedTXN EOAT WITH(NOLOCK) ON  EOAT.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID
			 INNER JOIN EmploymentProjectStatusDetail EPSD  WITH(NOLOCK) ON  EPSD.EmploymentOATXNID = EOAT.EmploymentOATXNID
			 INNER JOIN EmploymentProjectStatusMaster EPSM  WITH(NOLOCK) ON  EPSM.EmploymentProjectStatusMasterID = EPSD.EmploymentProjectStatusMasterID
		  WHERE MSS.SelectionID = S.SelectionID and MSS.ActionTaken = 7 		 
	   ),'-')
FROM dbo.MultipleSelection AS MS WITH (NOLOCK) 
	   INNER JOIN dbo.Selection AS S WITH (NOLOCK) ON S.SelectionID = MS.SelectionID
	   INNER JOIN dbo.SingleSelection AS SS WITH (NOLOCK) ON SS.SelectionID = S.SelectionID
	   INNER JOIN dbo.InterviewTXN AS IT WITH (NOLOCK) ON IT.MultipleSelectionID = MS.MultipleSelectionID
	   INNER JOIN dbo.InterviewMaster AS IM WITH (NOLOCK) ON IT.InterviewID= IM.InterviewID
	   INNER JOIN dbo.vw_CandidateBasicDetail CD WITH (NOLOCK) ON CD.CandidateID = S.CandidateID
	   INNER JOIN DBO.RequirementMaster RM WITH(NOLOCK) ON RM.RequirementID = S.RequirementID
	   LEFT JOIN DBO.RequirementLocation RL WITH(NOLOCK) ON RL.RequirementID = RM.RequirementID
	   LEFT JOIN AddressMaster RAM WITH(NOLOCK) ON RAM.AddressID = RL.AddressID
	   LEFT JOIN ZIPCodeMaster RZM WITH(NOLOCK) ON  RZM.ZIPCodeID = RAM.ZIPCodeID
	   LEFT JOIN CityMaster RCM WITH(NOLOCK) ON  RCM.CityID = RZM.CityID

	   left JOIN ClientHiringManagerMaster CHM WITH(NOLOCK) ON CHM.ClientHiringManagerID = IM.ClientHiringManagerID
	   LEFT JOIN ClientHiringManagerContactTxn CHMCT WITH(NOLOCK) ON CHM.ClientHiringManagerID = CHMCT.ClientHiringManagerID
	   LEFT JOIN AddressMaster AM WITH(NOLOCK) ON AM.AddressID = CHMCT.AddressID
	   LEFT JOIN ZIPCodeMaster ZM WITH(NOLOCK) ON  ZM.ZIPCodeID = AM.ZIPCodeID
	 
WHERE MS.ActionTaken>= 5
	   AND (MS.ActionTaken NOT IN (8,9,10))
	   AND CAST(MS.ActionTakenDate AS DATE) BETWEEN CAST('2014-01-01' AS DATE) AND CAST('2018-05-01' AS DATE)
	   --AND IT.InterviewID is null --S.CandidateID = 1325638 ----------  Select 278 + 475
ORDER BY  s.CandidateID, s.RequirementID

 
            SET NOCOUNT OFF;
				
              
         END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;
             ROLLBACK TRAN;
         END CATCH;
     END;

GO

