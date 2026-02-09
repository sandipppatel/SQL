
CREATE PROCEDURE [Usp_IU_CompanyMasterTxns]
-- =============================================
-- Author		: Drashti Patel
-- Create date	: 5th Dec 2019
-- Description	: Insert or update CompanyMaster's txn tables  
-- Revised: by Ravisha on 22 June 2023 - new fields added as per cab 8860
-- =============================================
@CompanyID				INT  =	0,
@dtBusinessType			SUPPLIERREGISTRATIONTXNTABLESTYPE READONLY,
@dtSupportSvr			SUPPLIERREGISTRATIONTXNTABLESTYPE READONLY,
@dtPopulationSupport	SUPPLIERREGISTRATIONTXNTABLESTYPE READONLY,
@dtAgeGroupSupport		SUPPLIERREGISTRATIONTXNTABLESTYPE READONLY,
@dtEducationCategory	SUPPLIERREGISTRATIONTXNTABLESTYPE READONLY,
@dtGovtAgencyCategory	SUPPLIERREGISTRATIONTXNTABLESTYPE READONLY,
@dtProvidersCategory	SUPPLIERREGISTRATIONTXNTABLESTYPE READONLY,
@dtRegionServed			SUPPLIERREGISTRATIONTXNTABLESTYPE READONLY,
@dtSupportLevel			SUPPLIERREGISTRATIONTXNTABLESTYPE READONLY,
@dtCertifications		SUPPLIERREGISTRATIONTXNTABLESTYPE READONLY,
@OtherEduCategory			    VARCHAR(200)						= NULL,
@OtherGovtCategory 		    VARCHAR(200)						= NULL,
@OtherSPCategory		    VARCHAR(200)						= NULL,
@UserID					INT	 =	0
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
             IF(@CompanyID <> 0
                AND @CompanyID IS NOT NULL)
                 BEGIN
                     
                     --Add to CompanyBusinessTypeTxn --Added by Drashti on 28th Nov 2019
                     DELETE FROM CompanyBusinessTypeTxn
                     WHERE CompanyID = @CompanyID;
                     INSERT INTO [dbo].[CompanyBusinessTypeTxn]
                     ([BusinessTypeID],
                      [CompanyID]
                     )
                            SELECT TxnTableID,
                                   @CompanyID
                            FROM @dtBusinessType;

                     --Add to CompanySupportServicesTXN --Added by Drashti on 28th Nov 2019
                     DELETE FROM CompanySupportServicesTXN
                     WHERE CompanyID = @CompanyID;
                     INSERT INTO [dbo].[CompanySupportServicesTXN]
                     ([SupportSvrID],
                      [CompanyID]
                     )
                            SELECT TxnTableID,
                                   @CompanyID
                            FROM @dtSupportSvr;

                     --Add to CompanyPopulationSupportTxn --Added by Drashti on 28th Nov 2019
                     DELETE FROM CompanyPopulationSupportTxn
                     WHERE CompanyID = @CompanyID;
                     INSERT INTO [dbo].[CompanyPopulationSupportTxn]
                     ([PopulationSupportID],
                      [CompanyID]
                     )
                            SELECT TxnTableID,
                                   @CompanyID
                            FROM @dtPopulationSupport;
                     --Add to CompanyAgeGroupSupportTxn --Added by Drashti on 28th Nov 2019
                     DELETE FROM CompanyAgeGroupSupportTxn
                     WHERE CompanyID = @CompanyID;
                     INSERT INTO [dbo].[CompanyAgeGroupSupportTxn]
                     ([AgeGroupSupportID],
                      [CompanyID]
                     )
                            SELECT TxnTableID,
                                   @CompanyID
                            FROM @dtAgeGroupSupport;
					 
					 DELETE FROM EducationCategoryTxn WHERE CompanyID = @CompanyID;
					 	INSERT INTO [dbo].EducationCategoryTxn
                             (EducationCategoryID,
                              [CompanyID],
							  Comment,
							  CreatedBy,
							  CreatedDate
                             ) 
						SELECT TxnTableID, @CompanyID, CASE WHEN TxnTableID = (SELECT TOP 1 EducationCategoryID FROM EducationCategoryMaster WITH(NOLOCK) where EducationCategoryText='Other') then @OtherEduCategory else NULL END, @UserID, GetDate()
                                    FROM @dtEducationCategory; 

					DELETE FROM GovtAgencyCategoryTxn WHERE CompanyID = @CompanyID;
					 	INSERT INTO [dbo].[GovtAgencyCategoryTxn]
                             ([GovtAgencyCategoryID],
                              [CompanyID],
							  Comment,
							  CreatedBy,
							  CreatedDate
                             ) 
						SELECT TxnTableID, @CompanyID, CASE WHEN TxnTableID = (SELECT TOP 1 GovtAgencyCategoryID FROM GovtAgencyCategoryMaster WITH(NOLOCK) where GovtAgencyCategoryText='Other') then @OtherGovtCategory else NULL END, @UserID, GetDate()
                                    FROM @dtGovtAgencyCategory; 


					DELETE FROM ProviderCategoryTxn WHERE CompanyID = @CompanyID;
					 INSERT INTO [dbo].[ProviderCategoryTxn]
                             ([ProviderCategoryID],
                              [CompanyID],
							  Comment,
							  CreatedBy,
							  CreatedDate
                             ) 
						SELECT TxnTableID, @CompanyID, CASE WHEN TxnTableID = (SELECT TOP 1 ProviderCategoryID FROM ProviderCategoryMaster WITH(NOLOCK) where ProviderCategoryText='Other') then @OtherSPCategory else NULL END, @UserID, GetDate()
                                    FROM @dtProvidersCategory; 

					DELETE FROM RegionServedTxn WHERE CompanyID = @CompanyID;
					 INSERT INTO [dbo].[RegionServedTxn]
                             ([RegionServedID],
                              [CompanyID],
							  CreatedBy,
							  CreatedDate
                             )
                                    SELECT TxnTableID,
                                           @CompanyID,
										   @UserID,
										   GETDATE()
                                    FROM @dtRegionServed;
									
					DELETE FROM SupportLevelTxn WHERE CompanyID = @CompanyID;
					 INSERT INTO [dbo].[SupportLevelTxn]
                             ([SupportLevelID],
                              [CompanyID],
							  CreatedBy,
							  CreatedDate
                             )
                                    SELECT TxnTableID,
                                           @CompanyID,
										   @UserID,
										   GETDATE()
                                    FROM @dtSupportLevel;

					 DELETE FROM CompanyCertificationTxn
                     WHERE CompanyID = @CompanyID;
					 INSERT INTO [dbo].[CompanyCertificationTxn]
                             ([CertificationsID],
                              [CompanyID],
							  CreatedBy,
							  CreatedDate
                             )
                                    SELECT TxnTableID,
                                           @CompanyID,
										   @UserID,
										   GETDATE()
                                    FROM @dtCertifications; 
                 END;
             SELECT @CompanyID;
         END TRY
         BEGIN CATCH
             EXEC dbo.Usperrorhandling;
         END CATCH;
     END;

GO

