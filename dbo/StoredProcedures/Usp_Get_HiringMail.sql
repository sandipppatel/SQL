CREATE PROCEDURE [Usp_Get_HiringMail]
	
--Author		: Haresh
--Created On	: 28/08/2015

	@OfferAcceptedID INT = 1
	
AS
BEGIN
	BEGIN TRY
		---SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
		SET NOCOUNT ON
		SELECT		
			oam.OfferAcceptedID
			,ss.RequirementID
			,ss.CandidateID
			,CONVERT(varchar(15),isnull(emp.EmploymentStartDate, oam.OfferAcceptedStartDate),101)as OfferAcceptedStartDate
			,rm.RequirementCode
			,rst.RequirementShiftTimingFrom			
			,client.ClientName
			,clientma.address1 as ClientAddress
			,isnull(clientma.CityName,'')+' '+isnull(clientma.StateShortName,'') as ClientLocation
							
			,clientma.ZIPCode as CCZIPCode
			,clientma.ZIPCodeID as CCZIPCodeID

			,cm.Prefix
			,CandidateName=ISNULL(isnull(FirstName,LastName),cm.Email) 
			,cm.Email
			,chhm.ClientHiringManagerName
			FROM OfferAcceptedMaster oam with(nolock)
				inner join OfferAcceptedTXN oTxn with(nolock)
					on oTxn.OfferAcceptedID=oam.OfferAcceptedID
				inner join MultipleSelection ms with(nolock)
					on ms.MultipleSelectionID=oTxn.MultipleSelectionID
				inner join Selection ss with(nolock)
					on ss.SelectionID=ms.SelectionID
				inner join CandidateMaster cm with(nolock)
					on cm.CandidateID=ss.CandidateID
				
				inner join RequirementMaster rm with(nolock)
					on rm.RequirementID=ss.RequirementID
				left join RequirementShiftTimings rst with(nolock)
					on rst.RequirementID=ss.RequirementID

				inner join ClientMaster client with(nolock)
					on client.ClientID=rm.ClientID
				left join ClientAddressTxn clientadd with(nolock)
					on clientadd.ClientID=client.ClientID
				left join vw_AddressDetail clientma with(nolock)
					on clientma .AddressID=clientadd.AddressID

				LEFT JOIN EmploymentOfferAcceptedTXN eoTXN WITH(NOLOCK)
							ON eoTXN.OfferAcceptedTXNID=oTxn.OfferAcceptedTXNID
				LEFT JOIN Employment EMP WITH(NOLOCK)
							ON EMP.EmploymentOATXNID=eoTXN.EmploymentOATXNID
						LEFT JOIN EmploymentDetail ED WITH(NOLOCK)
							ON ED.EmploymentOATXNID=eoTXN.EmploymentOATXNID
						LEFT JOIN vw_AddressDetail EDA WITH(NOLOCK)
							ON EDA.AddressID=ED.AddressID
				left outer join(
				select RequirementID,max(ClientHiringManagerID) as ClientHiringManagerID from RequirementHiringManagerTxn
	group by RequirementID 
				) HM on hm.RequirementID=ss.RequirementID
			left outer join ClientHiringManagerMaster chhm with(nolock)
				on chhm.ClientHiringManagerID=hm.ClientHiringManagerID
		WHERE oam.OfferAcceptedID=@OfferAcceptedID

		SET NOCOUNT OFF
	END TRY

	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

