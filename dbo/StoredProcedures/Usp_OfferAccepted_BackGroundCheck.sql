
-- =============================================
-- Author:		Haresh Kyada
-- Create date: 06-12-2015
-- Description: Insert/update Usp_IU_BackGroundCheck
-- Parameters	:	Exec [Usp_OfferAccepted_BackGroundCheck] @OfferAcceptedID=1159
-- =============================================
CREATE PROCEDURE [Usp_OfferAccepted_BackGroundCheck]
	@OfferAcceptedID INT =0	
	
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;

		SELECT 
				ss.SelectionID,
				BillRateFromClient,
				PayRateToCandidate,
				PayRateTypeID,
				ContractTypeID,
				ss.CandidateID,
				ss.RequirementID
				,oam.OfferAcceptedID
				,hbcd.BackgroundAndDrugCheckID
				,ApplicableSSN
				,HiringBackgroundAndDrugCheckStatus
				,dt.DrugSpecimenNumber
				,dt.LaboratoryName
				,dt.DrugTestComment
				,apc.ContactName as AlternateName
				,apc.Email as AlternateEmail
				,apc.ContactNumber as AlternateContact
				,apc.RelationshipOfContact as RelationShip
				,atc.IsAdmittedToCrime
				,atc.Address1 as CRAddress 
				,CriAddress.ZIPCode as CRZipCode 
				,CriAddress.ZIPCodeID as CRZipCodeID
				,CRFullAddress=concat(nullif(CriAddress.CityName,''),+ ',' + CriAddress.StateShortName,+ ',' + CriAddress.CountryShortName)
				,ni.IsRegisteredNurse
				,ni.LicenseNumber as RNLicenseNum
				,RNLicenseExpiry=CASE WHEN ni.LicenseExpirationDate = '1900-01-01 00:00:00.000' THEN '' 
				ELSE convert(varchar(15),ni.LicenseExpirationDate,101)  
				END 
				,eti.IsEquipmentNeeded
				,eti.EquipmentDetail
				,cc.CandidateCompanyName
				,cc.CompanyContactNumber
				,cc.CompanyEIN
				,ccc.ContactEmail as CCCContactEmail
				,ccc.ContactName as CCCContactName
				,ccc.Designation as CCCDesignation
				,ccc.ContactNumber as CCCContactNumber
				,cc.Address1 as CCAddress 
				,CCAddress.ZIPCode as CCZipcode 
				,CCAddress.ZIPCodeID as  CCZipcodeID
				,CCFullAddress=concat(nullif(CCAddress.CityName,''),+ ',' + CCAddress.StateShortName,+ ',' + CCAddress.CountryShortName)
				,pd.PassthroughDetails
				,awc.ActualWorkOrderText
				,SendMailByUser
				,SendMailDate=convert(varchar(12),SendMailDate,101)
				,SendMailUserName=um.DisplayUserName
    		 FROM OfferAcceptedMaster oam WITH(NOLOCK)
					INNER JOIN OfferAcceptedTXN oTxn WITH(NOLOCK)
						on oTxn.OfferAcceptedID=oam.OfferAcceptedID
					INNER JOIN MultipleSelection ms WITH(NOLOCK)
						on ms.MultipleSelectionID=oTxn.MultipleSelectionID
					INNER JOIN Selection ss WITH(NOLOCK)
						on ss.SelectionID=ms.SelectionID
			 
					LEFT JOIN HiringBackgroundAndDrugCheck hbcd WITH(NOLOCK)
						on oam.OfferAcceptedID=hbcd.OfferAcceptedID
					LEFT JOIN DrugTest dt WITH(NOLOCK)
						on dt.BackgroundAndDrugCheckID=hbcd.BackgroundAndDrugCheckID
					LEFT JOIN AlternatePointOfContact apc WITH(NOLOCK)
						on apc.BackgroundAndDrugCheckID=hbcd.BackgroundAndDrugCheckID
					
					LEFT JOIN AdmittedToCrime atc WITH(NOLOCK)
						on atc.BackgroundAndDrugCheckID=hbcd.BackgroundAndDrugCheckID
					LEFT JOIN dbo.vw_ZIPCodeMasterDetail CriAddress
						on CriAddress.ZIPCodeID=atc.ZIPCodeID

					LEFT JOIN NursingInformation ni WITH(NOLOCK)
						on ni.BackgroundAndDrugCheckID=hbcd.BackgroundAndDrugCheckID

					LEFT JOIN EquipmentTrackingInformation eti WITH(NOLOCK)
						on eti.BackgroundAndDrugCheckID=hbcd.BackgroundAndDrugCheckID

					LEFT JOIN CandidateCompany cc WITH(NOLOCK)
						on cc.BackgroundAndDrugCheckID=hbcd.BackgroundAndDrugCheckID
					LEFT JOIN CandidateCompanyContact ccc WITH(NOLOCK)
						on ccc.CandidateCompanyID=cc.CandidateCompanyID
					LEFT JOIN dbo.vw_ZIPCodeMasterDetail CCAddress
						on CCAddress.ZIPCodeID=cc.ZIPCodeID

					LEFT JOIN PassthroughDetail pd WITH(NOLOCK)
						on pd.BackgroundAndDrugCheckID=hbcd.BackgroundAndDrugCheckID
					LEFT JOIN ActualWorkOrder awc WITH(NOLOCK)
						on awc.BackgroundAndDrugCheckID=hbcd.BackgroundAndDrugCheckID
					LEFT JOIN UserMaster UM WITH(NOLOCK)
						on um.UserID= hbcd.SendMailByUser
					

				WHERE oam.OfferAcceptedID=@OfferAcceptedID

	
		exec Usp_OfferAcceptedContractTXN_ByOfferAccpeted  @OfferAcceptedID

		
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
	END CATCH;
END

GO

