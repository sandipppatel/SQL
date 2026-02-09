CREATE PROCEDURE [Beta_usp_IU_ComplianceParameters]
--================================================
-- Created By : Sweta Rana
-- Created Date : 18-12-2019
-- Insert/Update For Compliance Paramters -- For KPI
--================================================		
@OfferAcceptedID                     INT           = 0,
@ComplianceParmatersID			  INT		 =0,
@UpdatedI9Folder                     INT           = 0,
@UpdatedFolderWithHealthBenefitsForm INT           = 0,
@HeathInsuranceWaivers               INT           = 0,
@EEOCFiling                          INT           = 0,
@ErisaCompliance                     INT           = 0,
@WOTC                                INT           = 0,
@ClientDocumentsSignedUploaded       INT           = 0,
@ClientDocumentsExpirationManagment  INT           = 0,
@UserID                              INT           = 0,
@CompanyID                           TINYINT       = 0

AS
     BEGIN
         BEGIN TRY
		  IF(@ComplianceParmatersID=0)
			 BEGIN
				 INSERT INTO [dbo].[ComplianceParamters]
                                             ([OfferAcceptedID],
                                              [UpdatedI9Folder],
                                              [UpdatedFolderWithHealthBenefitsForm],
                                              [HeathInsuranceWaivers],
                                              [EEOCFiling],
                                              [ErisaCompliance],
                                              [Wotc],
                                              [ClientDocumentsSignedUploaded],
                                              [ClientDocumentsExpirationManagment],
                                              [CreatedBy],
                                              [CreatedDate],
                                              [CompanyID]
                                             )
                                             VALUES
                                             (@OfferAcceptedID,
                                              @UpdatedI9Folder,
                                              @UpdatedFolderWithHealthBenefitsForm,
                                              @HeathInsuranceWaivers,
                                              @EEOCFiling,
                                              @ErisaCompliance,
                                              @WOTC,
                                              @ClientDocumentsSignedUploaded,
                                              @ClientDocumentsExpirationManagment,
                                              @UserID,
                                              GETDATE(),
                                              @CompanyID
                                             );
			 END
		  ELSE
			 BEGIN
				IF EXISTS(SELECT 1 FROM ComplianceParamters WITH(NOLOCK) WHERE ComplianceParmatersID=@ComplianceParmatersID AND  OfferAcceptedID=@OfferAcceptedID)
					   BEGIN
						  UPDATE [dbo].[ComplianceParamters]
                               SET
                                   [UpdatedI9Folder] = @UpdatedI9Folder,
                                   [UpdatedFolderWithHealthBenefitsForm] = @UpdatedFolderWithHealthBenefitsForm,
                                   [HeathInsuranceWaivers] = @HeathInsuranceWaivers,
                                   [EEOCFiling] = @EEOCFiling,
                                   [ErisaCompliance] = @ErisaCompliance,
                                   [Wotc] = @WOTC,
                                   [ClientDocumentsSignedUploaded] = @ClientDocumentsSignedUploaded,
                                   [ClientDocumentsExpirationManagment] = @ClientDocumentsExpirationManagment,
							[ModifiedDate]=GETDATE(),
							[ModifiedBy]=@UserID
							WHERE
							ComplianceParmatersID=@ComplianceParmatersID 
							--AND  OfferAcceptedID=@OfferAcceptedID
							AND CompanyID=@CompanyID
					   END
				ELSE
				    BEGIN
					   	  INSERT INTO [dbo].[ComplianceParamters]
                                             ([OfferAcceptedID],
                                              [UpdatedI9Folder],
                                              [UpdatedFolderWithHealthBenefitsForm],
                                              [HeathInsuranceWaivers],
                                              [EEOCFiling],
                                              [ErisaCompliance],
                                              [Wotc],
                                              [ClientDocumentsSignedUploaded],
                                              [ClientDocumentsExpirationManagment],
                                              [CreatedBy],
                                              [CreatedDate],
                                              [CompanyID]
                                             )
                                             VALUES
                                             (@OfferAcceptedID,
                                              @UpdatedI9Folder,
                                              @UpdatedFolderWithHealthBenefitsForm,
                                              @HeathInsuranceWaivers,
                                              @EEOCFiling,
                                              @ErisaCompliance,
                                              @WOTC,
                                              @ClientDocumentsSignedUploaded,
                                              @ClientDocumentsExpirationManagment,
                                              @UserID,
                                              GETDATE(),
                                              @CompanyID
                                             );
				    END
				END

	   SET NOCOUNT OFF;
         END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;
             ROLLBACK TRAN;
         END CATCH;
     END;

GO

