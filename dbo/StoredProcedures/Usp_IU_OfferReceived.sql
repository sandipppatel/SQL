
CREATE PROCEDURE [Usp_IU_OfferReceived]
--=================================================
-- Author		: Nehal
-- Created On	: 01/06/2015
-- Description	: [Usp_IU_OfferReceived]

/*
	Parameters	:
			EXEC  [dbo].[Usp_IU_OfferReceived]
				//Will provide you param soon		
*/

--=================================================
	
@OfferReceivedID        INT           = 0,
@IsOfferReceived        BIT,
@OfferReceivedComment   NVARCHAR(MAX) = NULL	,

--Offer Received Information	
@OfferReceivedStartDate DATETIME,
@OfferReceivedEndDate   DATETIME      = NULL,
@BillRateFromClient     NUMERIC(9, 2)  = NULL,
@PayRateToCandidate     NUMERIC(9, 2)  = NULL,
@PayRateTypeID          INT           = 0,
@UserID                 INT           = 0,
@SelectionID            INT           = 0
AS
     BEGIN
         BEGIN TRY
             ---SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
             SET NOCOUNT ON;
             DECLARE @ID INT;
             DECLARE @MultipleSelectionID INT= 0;
             BEGIN TRAN;
             EXEC [dbo].[Usp_IU_MultipleSelection]
                  0,
                  6, -- Offer Received Action Id
                  @UserID,
                  @SelectionID,
                  @MultipleSelectionID OUTPUT;
             IF NOT EXISTS
             (
                 SELECT 1
                 FROM OfferReceivedTXN WITH (NOLOCK)
                 WHERE MultipleSelectionID = @MultipleSelectionID
             )
                 BEGIN
                     IF(NOT EXISTS
                       (
                           SELECT 1
                           FROM dbo.OfferReceivedMaster
                           WHERE OfferReceivedID = @OfferReceivedID
                       ))
                         BEGIN
                             INSERT INTO [dbo].OfferReceivedMaster
                             (IsOfferReceived,
                              OfferReceivedComment
                             )
                             VALUES
                             (@IsOfferReceived,
                              @OfferReceivedComment
                             );
                             SET @ID = IDENT_CURRENT('OfferReceivedMaster');
                             IF(@ID <> 0)
                                 BEGIN
                                     INSERT INTO [dbo].OfferReceivedTXN
                                     (MultipleSelectionID,
                                      OfferReceivedID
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
                     SELECT @OfferReceivedID = OfferReceivedID
                     FROM OfferReceivedTXN WITH (NOLOCK)
                     WHERE MultipleSelectionID = @MultipleSelectionID;
                     UPDATE [dbo].OfferReceivedMaster
                       SET
                           IsOfferReceived = @IsOfferReceived,
                           OfferReceivedComment = @OfferReceivedComment
                     WHERE OfferReceivedID = @OfferReceivedID;
                     SET @ID = @OfferReceivedID;
                 END;
             IF(@ID <> 0)
                 BEGIN
                     IF(@IsOfferReceived = 1)
                         BEGIN
                             IF(NOT EXISTS
                               (
                                   SELECT 1
                                   FROM [dbo].OfferReceivedInformation WITH (NOLOCK)
                                   WHERE OfferReceivedID = @OfferReceivedID
                               ))
                                 BEGIN
                                     IF(@OfferReceivedStartDate IS NOT NULL)
                                         BEGIN
                                             INSERT INTO [dbo].OfferReceivedInformation
                                             (OfferReceivedID,
                                              OfferReceivedStartDate,
                                              OfferReceivedEndDate,
                                              BillRateFromClient,
                                              PayRateToCandidate,
                                              PayRateTypeID
                                             )
                                             VALUES
                                             (@ID,
                                              @OfferReceivedStartDate,
                                              @OfferReceivedEndDate,
                                              @BillRateFromClient,
                                              @PayRateToCandidate,
                                              @PayRateTypeID
                                             );
                                         END;
                                 END;
                             ELSE
                                 BEGIN
                                     UPDATE [dbo].OfferReceivedInformation
                                       SET
                                           OfferReceivedID = @ID,
                                           OfferReceivedStartDate = @OfferReceivedStartDate,
                                           OfferReceivedEndDate = @OfferReceivedEndDate,
                                           BillRateFromClient = @BillRateFromClient,
                                           PayRateToCandidate = @PayRateToCandidate,
                                           PayRateTypeID = @PayRateTypeID
                                     WHERE OfferReceivedID = @OfferReceivedID;
                                 END;
                         END;
                     ELSE
                         BEGIN
                             DELETE FROM OfferReceivedInformation
                             WHERE OfferReceivedID = @OfferReceivedID;
                         END;
                 END;
             EXEC [dbo].[Usp_IU_SingleSelection]
                  6, -- Offer Received Action Id
                  @SelectionID;
             SELECT @ID;
             COMMIT TRAN;
             SET NOCOUNT OFF;
         END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;
             ROLLBACK TRAN;
         END CATCH;
     END;

GO

