


CREATE PROCEDURE [Beta_usp_IU_Prospective]
--==================================================
--	Author		: Haresh Kyada
--	Created On	: 11/12/2018
--	Description	: [Beta_usp_IU_Prospective]
--==================================================
@ProspectiveID              INT           = 0
,@ContractTypeID             INT           = 0
,@ProspectiveDistanceInMiles NUMERIC(9, 2)  =0
,@Amount                     NUMERIC(9, 2)  = 0
,@PayRateID                  INT           = 0
,@Avaliability               VARCHAR(100)  = NULL
,@Comments                   VARCHAR(1000) = NULL
,@VendorID                   INT           = 0
,@SelectionID                INT           = 0
,@UserID                     INT           = 0
,@CompanyID                  TINYINT= 0
AS
     BEGIN
         BEGIN TRY
             ---SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
             SET NOCOUNT ON;
             DECLARE @ID INT= 0;
             DECLARE @MultipleSelectionID INT= 0;
             BEGIN TRAN;		   
             EXEC [dbo].[Beta_usp_IU_MultipleSelection]
                0,
                2, -- Prospection Action Id
                @UserID,
                @SelectionID,
				@CompanyID,
				@MultipleSelectionID OUTPUT;
             
             IF NOT EXISTS(SELECT 1 FROM ProspectiveTXN WITH (NOLOCK)
                 WHERE MultipleSelectionID = @MultipleSelectionID AND CompanyID=@CompanyID
             )
                 BEGIN
                     IF(NOT EXISTS
                       (
                           SELECT 1
                           FROM dbo.ProspectiveMaster WITH (NOLOCK)
                           WHERE ProspectiveID = @ProspectiveID AND CompanyID=@CompanyID
                       ))
                         BEGIN
                             INSERT INTO [dbo].[ProspectiveMaster]
                             (ContractTypeID,
                              ProspectiveDistanceInMiles,
                              Amount,
                              PayRateID,
                              [Availability],
                              Comments,
							  CompanyID
                             )
                             VALUES
                             (@ContractTypeID,
                              @ProspectiveDistanceInMiles,
                              @Amount,
                              @PayRateID,
                              @Avaliability,
                              @Comments,
							  @CompanyID
                             );
                             SET @ID = IDENT_CURRENT('ProspectiveMaster');
                             IF(@ID <> 0)
                                 BEGIN
                                     INSERT INTO [dbo].ProspectiveTXN
                                     (MultipleSelectionID,
                                      ProspectiveID,
									  CompanyID
                                     )
                                     VALUES
                                     (@MultipleSelectionID,
                                      @ID,
									  @CompanyID
                                     );
                                 END;
                         END;
                 END;
             ELSE
                 BEGIN
                     SELECT @ProspectiveID = ProspectiveID
                     FROM ProspectiveTXN WITH (NOLOCK)
                     WHERE MultipleSelectionID = @MultipleSelectionID AND CompanyID=@CompanyID;
                     UPDATE [dbo].[ProspectiveMaster]
                       SET
                           ContractTypeID = @ContractTypeID,
                           ProspectiveDistanceInMiles = @ProspectiveDistanceInMiles,
                           Amount = @Amount,
                           PayRateID = @PayRateID,
                           [Availability] = @Avaliability,
                           Comments = @Comments
                     WHERE ProspectiveID = @ProspectiveID AND CompanyID=@CompanyID;
                     SET @ID = @ProspectiveID;
                 END;
             IF(@ID <> 0)
                 BEGIN
                     IF(NOT EXISTS
                       (
                           SELECT 1
                           FROM [dbo].ProspectiveVendor WITH (NOLOCK)
                           WHERE ProspectiveID = @ProspectiveID  AND CompanyID=@CompanyID
                       ))
                         BEGIN
                             IF(@VendorID <> 0)
                                 BEGIN
                                     INSERT INTO [dbo].ProspectiveVendor
                                     (ProspectiveID
                                      ,VendorID
									  ,CompanyID
                                     )
                                     VALUES
                                     (@ID,
                                      @VendorID
									  ,@CompanyID
                                     );
                                 END;
                         END;
                     ELSE
                         BEGIN
							IF(@VendorID <> 0)
								BEGIN
									 UPDATE [dbo].ProspectiveVendor
									   SET
										   ProspectiveID = @ID,
										   VendorID = @VendorID
									 WHERE ProspectiveID = @ProspectiveID AND CompanyID=@CompanyID;
								END
							ELSE
								BEGIN
									DELETE FROM ProspectiveVendor WHERE ProspectiveID = @ProspectiveID AND CompanyID=@CompanyID; 
								END
                         END;
                 END;
             EXEC [dbo].[Beta_usp_IU_SingleSelection]
                  2 -- Prospection Action Id
                  ,@SelectionID
				  ,@CompanyID
             
			 SELECT @ID;
			 COMMIT TRAN;
			 
             SET NOCOUNT OFF;
				RETURN @ID
		 END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;
             ROLLBACK TRAN;
         END CATCH;
     END;

GO

