-- =============================================
-- Author:		Haresh Kyada
-- Create date: 04-12-2015
-- Description: Insert/update [Usp_GetCorpToCorp_Vendor]
-- Parameters	:	Exec [[Usp_GetCorpToCorp_Vendor]]  
-- =============================================
CREATE PROCEDURE [Usp_Get_PurchaseOrderOrConfirmationLetter_Info]
	@OfferAcceptedID INT =0
	,@CorpToCorp INT =0
	,@PurchaseOrder INT =0
AS 
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;
	DECLARE @VendorID int =0
	
	select @VendorID=VendorID from OfferAcceptedContractTXN with(nolock)
		where OfferAcceptedID=@OfferAcceptedID
		and SubContractTypeID in(@CorpToCorp,@PurchaseOrder)


		SELECT oam.OfferAcceptedID
			,BillRateFromClient
			,PayRateToCandidate
			,PayRateTypeID
			,ContractTypeID
			,CONVERT(varchar(15),OfferAcceptedStartDate,101)as OfferAcceptedStartDate
			,ss.RequirementID
			,ss.CandidateID
			,rm.RequirementCode
			,rm.RequirementDuration
			,rm.JobTitleID
			,jtm.JobTitleText
			,client.ClientName
			,rma.address1 as ClientAddress
			,isnull(rma.CityName,'')+','+isnull(rma.StateShortName,'') as ClientLocation
			,rma.ZIPCode as CCZIPCode
			,rma.ZIPCodeID as CCZIPCodeID

			,cm.Prefix
			,cm.FirstName
			,cm.MiddleName
			,cm.LastName
			,SSN=case when HBDC.ApplicableSSN is not null then HBDC.ApplicableSSN else  cm.SSN  end 
			,cma.address1 as Address1
			,cma.address2 as Address2
			,isnull(cma.CityName,'')+','+isnull(cma.StateShortName,'') as CandidateLocation
			,cma.ZIPCode as ZIPCode
			,cma.ZIPCodeID as ZIPCodeID
			,@VendorID as VendorID
			,VendorName=(select VendorName from VendorMaster where VendorID=@VendorID)
			FROM OfferAcceptedMaster oam with(nolock)
				inner join OfferAcceptedTXN oTxn with(nolock)
					on oTxn.OfferAcceptedID=oam.OfferAcceptedID
				inner join MultipleSelection ms with(nolock)
					on ms.MultipleSelectionID=oTxn.MultipleSelectionID
				inner join Selection ss with(nolock)
					on ss.SelectionID=ms.SelectionID
				inner join CandidateMaster cm with(nolock)
					on cm.CandidateID=ss.CandidateID
				inner join CandidateContactTxn cct with(nolock)
					on cct.CandidateID=cm.CandidateID
				inner join vw_AddressDetail cma with(nolock)
					on cma.AddressID=cct.AddressID
				inner join RequirementMaster rm with(nolock)
					on rm.RequirementID=ss.RequirementID
				inner join JobTitleMaster jtm with(nolock)
					on jtm.JobTitleID=rm.JobTitleID
				inner join ClientMaster client with(nolock)
					on client.ClientID=rm.ClientID

				left join RequirementLocation rl with(nolock)
					on rl.RequirementID=RM.RequirementID
				inner join vw_AddressDetail rma with(nolock)
					on rma.AddressID=rl.AddressID
				left outer join HiringBackgroundAndDrugCheck HBDC with(nolock)
					on hbdc.OfferAcceptedID=oam.OfferAcceptedID
		WHERE oam.OfferAcceptedID=@OfferAcceptedID

		
		
			
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
	END CATCH;
END

GO

