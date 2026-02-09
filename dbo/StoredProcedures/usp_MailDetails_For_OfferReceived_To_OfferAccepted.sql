---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
CREATE PROCEDURE [usp_MailDetails_For_OfferReceived_To_OfferAccepted] 
/*
	Author		:	Shailesh Desai 
	Created date:	14-Mar-2018
	Description	:	Mail Template Details...
 	Parameters	:	EXEC	 [dbo].[usp_MailDetails_For_OfferReceived_To_OfferAccepted] 
							@RequirementID  = 46048 ,
							@CandidateID =  1241124
*/
(@RequirementID INT = 0,
@CandidateID int=0)
AS

BEGIN
  BEGIN TRY
    SET NOCOUNT ON

    SELECT	
						HSM.HiringStatusText AS 'HiringStatus',	
						ISNULL(nullif(CONCAT(FirstName,' ',NULLIF(CONCAT(LastName,' '),' ')),''),CC.Email)AS CandidateName,					
						CM.ClientName,
						RM.RequirementCode,						
						JTM.JobTitleText,
						RM.RequirementJobDescription,
						CC.CandidateID,
						RM.RequirementID,
						ctm.CityName +','+ stm.StateName AS Worklocation,
						ACname.DisplayUserName as 'AccountManager',	
						ISNULL(OAM.BillRateFromClient,0) AS BillRate,
						ISNULL(OAM.PayRateToCandidate,0) AS PayRate,				
						OTRate = ISNULL((SELECT TOP 1 ExemptOverTimeRate
								FROM EmploymentRate ER WITH (NOLOCK) 
								WHERE ER.EmploymentOATXNID = EOATXN.EmploymentOATXNID),0) -- Added by Nehal for Exempt OT
						,ISNULL(OAPD.PerDiemAmount,0) AS PerdiemRate
						,ExemptStatus = CASE WHEN RM.FLSAClassificationID = 1 THEN 'Exempt' ELSE 'Non-exempt' END -- Added by Shailesh for Exempt Status
						 from  OfferAcceptedMaster OAM WITH(NOLOCK)	
							inner join OfferAcceptedTXN OAT WITH(NOLOCK)		on OAM.OfferAcceptedID=OAT.OfferAcceptedID
							inner join MultipleSelection MS WITH(NOLOCK)		on MS.MultipleSelectionID=OAT.MultipleSelectionID
							inner join Selection S WITH(NOLOCK)					on S.SelectionID=MS.SelectionID
							inner join RequirementMaster RM WITH(NOLOCK)		on RM.RequirementID=S.RequirementID
							inner join JobTitleMaster JTM WITH(NOLOCK)			on JTM.JobTitleID=RM.JobTitleID
							inner join ClientMaster CM WITH(NOLOCK)				on CM.ClientID=RM.ClientID							
							inner join RequirementUserTxn RUT WITH(NOLOCK)		on RUT.RequirementID=RM.RequirementID
							left outer join UserMaster ACname WITH(NOLOCK)		on ACname.UserID=RUT.AccountManager
							inner join CandidateMaster CC WITH(NOLOCK)			on CC.CandidateID=S.CandidateID
							inner join SingleSelection SS WITH(NOLOCK)			on SS.SelectionID=S.SelectionID
							inner join HiringStatusMaster HSM WITH(NOLOCK)				on HSM.HiringStatusID=OAM.HiringStatusID
							INNER JOIN EmploymentOfferAcceptedTXN EOATXN WITH (NOLOCK) on EOATXN.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID
							Inner Join RequirementLocation RL  WITH (NOLOCK) on RL.RequirementID = RM.RequirementID
							LEFT JOIN AddressMaster ams WITH (NOLOCK) ON rl.AddressID = ams.AddressID
							LEFT JOIN ZIPCodeMaster zm WITH (NOLOCK) ON zm.ZIPCodeID = ams.ZIPCodeID
							LEFT JOIN CityMaster ctm WITH (NOLOCK) ON ctm.CityID = zm.CityID
							LEFT JOIN StateMaster stm WITH (NOLOCK) ON stm.StateID = ctm.StateID
							LEFT JOIN CountryMaster cttm WITH (NOLOCK) ON stm.CountryID = cttm.CountryID
							LEFT OUTER JOIN OfferAcceptedPerDiem OAPD WITH (NOLOCK) ON OAPD.OfferAcceptedID = OAM.OfferAcceptedID

							WHERE SS.ActionID =  7 								
								AND Ms.ActionTaken = 7
								AND S.CandidateID = @CandidateID
								AND S.RequirementID = @RequirementID

  END TRY
  BEGIN CATCH
    EXEC uspErrorHandling
  END CATCH;
END

GO

