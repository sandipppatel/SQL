


CREATE PROCEDURE [Usp_IU_Prospective]
--==================================================
--	Author		: Nehal
--	Created On	: 01/06/2015
--	Description	: [Usp_IU_Prospective]
--				 Task 1467 -Nikita
/*
	Parameters	:
			EXEC  [dbo].[Usp_IU_Prospective]
				//Will provide you param soon		
*/

--==================================================
@ProspectiveID              INT           = 0,
@ContractTypeID             INT           = 0,
@ProspectiveDistanceInMiles NUMERIC(9, 2)  = 0,
@Amount                     NUMERIC(9, 2)  = 0,
@PayRateID                  INT           = 0,
@Avaliability               VARCHAR(100)  = NULL,
@Comments                   VARCHAR(1000) = NULL,
@VendorID                   INT           = 0,
@SelectionID                INT           = 0,
@UserID                     INT           = 0
AS
     BEGIN
         BEGIN TRY
             ---SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
             SET NOCOUNT ON;
             DECLARE @ID INT= 0;
             DECLARE @MultipleSelectionID INT= 0;
             BEGIN TRAN;		   
             EXEC [dbo].[Usp_IU_MultipleSelection]
                  0,
                  2, -- Prospection Action Id
                  @UserID,
                  @SelectionID,
			   @MultipleSelectionID OUTPUT;
             
             IF NOT EXISTS
             (
                 SELECT 1
                 FROM ProspectiveTXN WITH (NOLOCK)
                 WHERE MultipleSelectionID = @MultipleSelectionID
             )
                 BEGIN
                     IF(NOT EXISTS
                       (
                           SELECT 1
                           FROM dbo.ProspectiveMaster WITH (NOLOCK)
                           WHERE ProspectiveID = @ProspectiveID
                       ))
                         BEGIN
                             INSERT INTO [dbo].[ProspectiveMaster]
                             (ContractTypeID,
                              ProspectiveDistanceInMiles,
                              Amount,
                              PayRateID,
                              [Availability],
                              Comments
                             )
                             VALUES
                             (@ContractTypeID,
                              @ProspectiveDistanceInMiles,
                              @Amount,
                              @PayRateID,
                              @Avaliability,
                              @Comments
                             );
                             SET @ID = IDENT_CURRENT('ProspectiveMaster');
                             IF(@ID <> 0)
                                 BEGIN
                                     INSERT INTO [dbo].ProspectiveTXN
                                     (MultipleSelectionID,
                                      ProspectiveID
                                     )
                                     VALUES
                                     (@MultipleSelectionID,
                                      @ID
                                     );
                                 END;
                         END;
                 END;
             ELSE
                 BEGIN
                     SELECT @ProspectiveID = ProspectiveID
                     FROM ProspectiveTXN WITH (NOLOCK)
                     WHERE MultipleSelectionID = @MultipleSelectionID;
                     UPDATE [dbo].[ProspectiveMaster]
                       SET
                           ContractTypeID = @ContractTypeID,
                           ProspectiveDistanceInMiles = @ProspectiveDistanceInMiles,
                           Amount = @Amount,
                           PayRateID = @PayRateID,
                           [Availability] = @Avaliability,
                           Comments = @Comments
                     WHERE ProspectiveID = @ProspectiveID;
                     SET @ID = @ProspectiveID;
                 END;
             IF(@ID <> 0)
                 BEGIN
                     IF(NOT EXISTS
                       (
                           SELECT 1
                           FROM [dbo].ProspectiveVendor WITH (NOLOCK)
                           WHERE ProspectiveID = @ProspectiveID
                       ))
                         BEGIN
                             IF(@VendorID <> 0)
                                 BEGIN
                                     INSERT INTO [dbo].ProspectiveVendor
                                     (ProspectiveID,
                                      VendorID
                                     )
                                     VALUES
                                     (@ID,
                                      @VendorID
                                     );
                                 END;
                         END;
                     ELSE
                         BEGIN
                             UPDATE [dbo].ProspectiveVendor
                               SET
                                   ProspectiveID = @ID,
                                   VendorID = @VendorID
                             WHERE ProspectiveID = @ProspectiveID;
                         END;
                 END;
             EXEC [dbo].[Usp_IU_SingleSelection]
                  2, -- Prospection Action Id
                  @SelectionID;
             
			 SELECT @ID;
			 COMMIT TRAN;
			 
             SET NOCOUNT OFF;
				return @ID
		 END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;
             ROLLBACK TRAN;
         END CATCH;
     END;

GO

