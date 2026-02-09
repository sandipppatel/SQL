
CREATE PROCEDURE [usp_SC_Get_OfferReceived] 
/*
Author		:	Haresh Kyada
Created Date:	28 JUL 2022
Description :	Get Offer Received Master data 

exec usp_SC_Get_OfferReceived 131

-- Revised History:
--  Name : Sunil Patel
--	Date : 12th Sept 2022
--	DESC : GEt correct OfferReceivedStartDate and add some missing fields

	Name : Aravindhan
	Date : 22 Sept 2022	
	DESC : Paytype text and currency name added

	Name : Aravindhan
	Date : 28 Sept 2022	
	DESC : HiringManagerName

	
--  Name : Aravindhan
--	Date : 23-MAY-2023
--	DESC : Requirement CLIENT ID Added AND BillRateFromClient
*/

@OfferReceivedID INT = 0 
AS
BEGIN
  BEGIN TRY
    SET NOCOUNT ON

		IF(@OfferReceivedID <> 0)
			BEGIN
				SELECT ORM.OfferReceivedID
					,ORM.IsOfferReceived
					,ORM.OfferReceivedComment
					,OfferReceivedStartDate=CONVERT(VARCHAR(10),ORI.OfferReceivedStartDate,126)
					,OfferReceivedEndDate=CONVERT(VARCHAR(10),ORI.OfferReceivedEndDate,126)
					,S.CandidateID
					,S.RequirementID
					,S.SelectionID
					,ORI.OfferReceivedInformationID
					,ORI.BillRateFromClient
					,ORI.PayRateToCandidate
					,ORI.PayRateTypeID
					,(SELECT Name FROM CurrencyMaster CM WITH(NOLOCK) WHERE CM.CurrencyID = ORI.CurrencyID) As CurrencyName	
					,(SELECT PayTypeText FROM PayTypeMaster PM WITH(NOLOCK) WHERE PM.PayTypeID = ORI.PayTypeID) As PayTypeText
					,PRT.PayRateTypeText AS PayFrequency
					,ORI.CompanyID
					,ORI.EmailForNegotiation
					,ORI.PhoneForNegotiation
					,ORI.WorkDuration
					,ORI.ClientHiringManagerID
					,ORI.AccountManagerID
					,ORI.CurrencyID	
					,(SELECT DisplayUserName FROM UserMaster UM WITH(NOLOCK) WHERE UM.userid = ORI.AccountManagerID) As AccountManagerName
					,(SELECT ClientHiringManagerName FROM ClientHiringManagerMaster CHM WITH(NOLOCK) WHERE CHM.ClientHiringManagerID = ORI.ClientHiringManagerID) As HiringManagerName
					,ORI.PayTypeID	
					,ORI.BillRateFromClient
					,RM.RequirementID,
					RM.ClientID,
					RM.RequirementCode,	 
					RM.RequirementJobDescription,
					RM.RequirementDuration as WorkDuration,
					JM.JobTypeText AS JobType,
					JTM.JobTitleText,				
					AD.FullAddress AS WorkAddress,
					CONCAT(CM.FirstName,' ', CM.LastName) CandidateName,
					CLM.ClientName,
					ROT.DisplayCaption  as WorkLocation
					--,Concat(RST.RequirementShiftTimingFrom,'-',RequirementShiftTimingTo) AS ShiftDuration
					,RST.RequirementHoursPerWeek  AS ShiftDuration
					,( select TOP 1 RCT.ContractTypeID from 	RequirementContractTypeTxn) AS ContractTypeID									
				FROM [dbo].OfferReceivedMaster ORM WITH (NOLOCK) 
					INNER JOIN OfferReceivedTXN oTxn WITH (NOLOCK)  ON oTxn.OfferReceivedID=ORM.OfferReceivedID
					INNER JOIN MultipleSelection MS WITH (NOLOCK) ON MS.MultipleSelectionID= oTxn.MultipleSelectionID
					INNER JOIN Selection S WITH (NOLOCK) ON S.SelectionID= MS.SelectionID
					INNER JOIN SingleSelection SS WITH (NOLOCK) ON SS.SelectionID= S.SelectionID
					LEFT JOIN OfferReceivedInformation ORI WITH (NOLOCK) ON ORM.OfferReceivedID = ORI.OfferReceivedID
					LEFT JOIN PayRateTypeMaster PRTM WITH (NOLOCK) ON PRTM.PayRateTypeID = ORI.PayRateTypeID
					INNER JOIN RequirementMaster RM WITH (NOLOCK) 
						ON S.RequirementID = RM.RequirementID
					INNER JOIN CandidateMaster CM  WITH (NOLOCK) 
						ON S.CandidateID = CM.CandidateID	
					INNER JOIN ClientMaster CLM WITH (NOLOCK) 
						ON CLM.ClientID= RM.ClientID	
					INNER JOIN JobTitleMaster JTM WITH(NOLOCK) 
						ON JTM.JobtitleID=RM.JobTitleID
					LEFT JOIN RequirementLocation RL WITH (NOLOCK) 
						ON RL.RequirementID = RM.RequirementID
					LEFT JOIN [dbo].[vw_SC_AddressDetail] AD WITH(NOLOCK)
						ON AD.AddressID=RL.AddressID	
					LEFT JOIN RemoteOptionTypeMaster ROT WITH (NOLOCK) 
						on ROT.RemoteOptionTypeID = RM.RemoteOptionTypeID
					LEFT JOIN RequirementShiftTimings RST WITH (NOLOCK) 
						on RST.RequirementID = RM.RequirementID
					INNER JOIN JobTypeMaster JM with (NoLock) 
						ON JM.JobTypeID = RM.JobTypeID
					LEFT JOIN RequirementContractTypeTxn RCT with (NoLock)
						ON RCT.RequirementID = RM.RequirementID
					LEFT JOIN PayRateTypeMaster PRT with (NoLock)
						ON PRT.PayRateTypeID = ORI.PayRateTypeID
					WHERE ORM.OfferReceivedID=@OfferReceivedID

			END
			
		SET NOCOUNT OFF
	END TRY
	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

