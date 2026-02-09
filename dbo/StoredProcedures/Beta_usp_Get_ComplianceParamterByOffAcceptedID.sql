

CREATE PROCEDURE [Beta_usp_Get_ComplianceParamterByOffAcceptedID] 
--------------------------------------------------------
--Create By : Sweta Rana
--Updated Date : 18-12-2019
-- Desc : Select Compliance Paremters by Offer Accpted ID
-- EXEC [dbo].[Beta_usp_Get_ComplianceParamterByOffAcceptedID] 1,1028
------------------------------------------------------------
@CompanyID TINYINT=0
,@OfferAcceptedID INT = 0
AS
BEGIN
  BEGIN TRY
    SET NOCOUNT ON
		IF(@OfferAcceptedID > 0) 			
			BEGIN
				SELECT @OfferAcceptedID as OfferAcceptedID
					,UpdatedI9Folder
					,UpdatedFolderWithHealthBenefitsForm
					,HeathInsuranceWaivers
					,EEOCFiling
					,ErisaCompliance
					,Wotc as WOTC
					,ClientDocumentsSignedUploaded
					,ClientDocumentsExpirationManagment
					,ComplianceParmatersID
				FROM ComplianceParamters CP 	WITH (NOLOCK) WHERE CP.OfferAcceptedID=@OfferAcceptedID	
			END

	SET NOCOUNT OFF
	END TRY
	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

