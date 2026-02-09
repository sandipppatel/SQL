
CREATE PROCEDURE [Usp_SC_GetAll_OfferExtendOverView]
-- =============================================
-- Author:		Aravindhan
-- Create date:	17 AUG 2022
-- Description:	Get the list of extended offer to display in offerExtend stage 
-- Exec [Usp_SC_GetAll_OfferExtendOverView] 161
--select top 10 * from OfferReceivedInformation order by 1 desc
--select top 5 * from OfferReceivedTXN order by 1 desc


@OfferReceivedID INT = 0
AS
     BEGIN
         SET NOCOUNT ON;
            BEGIN TRY			            
                select 
					OFI.OfferReceivedInformationID
					,OFI.OfferReceivedStartDate
					,OFI.OfferReceivedEndDate
					,OFI.BillRateFromClient
					,OFI.PayRateToCandidate
					,OFI.PayRateTypeID
					,OFI.EmailForNegotiation
					,OFI.PhoneForNegotiation
					,OFI.WorkDuration
					,OFI.ClientHiringManagerID
					,OFI.AccountManagerID
					,OFI.CurrencyID
					,PayTypeID
					,JM.JobTypeText AS JobType
					,S.SelectionID  
					,S.CandidateID,
					RM.RequirementCode,
					RM.RequirementID,	 
					RM.RequirementJobDescription,
					RM.RequirementDuration as WorkDuration,
					JTM.JobTitleText,				
					AD.FullAddress AS WorkAddress,
					CONCAT(CM.FirstName,' ', CM.LastName) CandidateName,
					CLM.ClientName,
					ROT.DisplayText  as WorkLocation				
			   	
							   from RequirementMaster RM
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
					INNER JOIN Selection S WITH (NOLOCK) 
						ON S.RequirementID = RM.RequirementID
					INNER JOIN CandidateMaster CM  WITH (NOLOCK) 
						ON S.CandidateID = CM.CandidateID	
					INNER JOIN MultipleSelection MS  WITH (NOLOCK) 
						ON MS.SelectionID = S.SelectionID 
					INNER JOIN OfferReceivedTXN ORT  WITH (NOLOCK) 
						ON ORT.MultipleSelectionID = Ms.MultipleSelectionID
					INNER JOIN OfferReceivedInformation OFI with (NoLock) 
						ON OFI.OfferReceivedID = ORT.OfferReceivedID
					INNER JOIN JobTypeMaster JM with (NoLock) 
						ON JM.JobTypeID = RM.JobTypeID							 				
			       WHERE ORT.OfferReceivedID = @OfferReceivedID									 							 			             
            END TRY
         BEGIN CATCH
             EXEC dbo.Usperrorhandling;
         END CATCH;
         SET NOCOUNT OFF;
     END

GO

