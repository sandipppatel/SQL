

CREATE PROCEDURE [Usp_SC_IU_OfferReceived]
--=================================================      
-- Author  : Haresh Kyada      
-- Created On : 27 JUL 2022      
-- Description : Insert or update Send offer      
--=================================================      
@OfferReceivedID INT = 0
, @IsOfferReceived BIT
, @OfferReceivedComment NVARCHAR(MAX) = NULL
, @OfferReceivedStartDate DATETIME = NULL
, @OfferReceivedEndDate DATETIME = NULL
, @BillRateFromClient NUMERIC(9, 2) = NULL
, @PayRateToCandidate NUMERIC(9, 2) = NULL
, @PayRateTypeID INT = 0
, @UserID INT = 0
, @SelectionID INT = 0
, @EmailForNegotiation VARCHAR(255) = NULL
, @PhoneForNegotiation VARCHAR(15) = NULL
, @WorkDuration INT = NULL
, @ClientHiringManagerID INT = NULL
, @AccountManagerID INT = NULL
, @CurrencyID INT = NULL
, @PayTypeID INT = NULL
, @CompanyID INT = 1
AS
BEGIN
	BEGIN TRY
		---SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED      
		SET NOCOUNT ON;
		DECLARE @ID INT;
		DECLARE @MultipleSelectionID INT = 0;


		IF (@ClientHiringManagerID = 0)
		BEGIN
			SET @ClientHiringManagerID = NULL
		END

		IF NOT EXISTS (SELECT
					1
				FROM clienthiringmanagermaster
				WHERE ClientHiringManagerID = @ClientHiringManagerID)
		BEGIN
			SET @ClientHiringManagerID = NULL
		END
		--select user ID based on SA user      
		DECLARE @SPUserID INT = @UserID
		--SELECT @SPUserID=UserID FROM UserMaster WITH(NOLOCK) WHERE UserEmail IN(SELECT UserEmail FROM SourceAbled.DBO.UserMaster WITH(NOLOCK) WHERE UserID=@UserID)      


		--BEGIN TRAN;      
		EXEC [dbo].[Usp_SC_IU_MultipleSelection] 0
												,6
												, -- Offer Received Action Id      
												 @SPUserID
												,@SelectionID
												,@CompanyID
												,@MultipleSelectionID OUTPUT;


		IF (@OfferReceivedEndDate IS NULL)
		BEGIN
			IF (@WorkDuration IS NOT NULL)
			BEGIN
				IF (@OfferReceivedStartDate IS NOT NULL)
				BEGIN
					SET @OfferReceivedEndDate = DATEADD(MONTH, @WorkDuration, @OfferReceivedStartDate)
				END
			END
		END
		DECLARE @OfferReceivedInformationID INT = 0
		IF NOT EXISTS (SELECT
					1
				FROM OfferReceivedTXN WITH (NOLOCK)
				WHERE MultipleSelectionID = @MultipleSelectionID)
		BEGIN
			IF NOT EXISTS (SELECT
						1
					FROM dbo.OfferReceivedMaster
					WHERE OfferReceivedID = @OfferReceivedID)
			BEGIN
				INSERT INTO [dbo].OfferReceivedMaster (IsOfferReceived,
				OfferReceivedComment, CompanyID)
					VALUES (@IsOfferReceived, @OfferReceivedComment, @CompanyID);
				SET @ID = IDENT_CURRENT('OfferReceivedMaster');
				IF (@ID <> 0)
				BEGIN
					INSERT INTO [dbo].OfferReceivedTXN (MultipleSelectionID,
					OfferReceivedID, CompanyID)
						VALUES (@MultipleSelectionID, @ID, @CompanyID);
				END;
			END;
		END;
		ELSE
		BEGIN
			SELECT
				@OfferReceivedID = OfferReceivedID
			FROM OfferReceivedTXN WITH (NOLOCK)
			WHERE MultipleSelectionID = @MultipleSelectionID;
			
			UPDATE [dbo].OfferReceivedMaster
			SET IsOfferReceived = @IsOfferReceived
			   ,OfferReceivedComment = @OfferReceivedComment
			WHERE OfferReceivedID = @OfferReceivedID;
			SET @ID = @OfferReceivedID;
		END;
		IF (@ID <> 0)
		BEGIN
			--offer received comment log      
			EXEC Usp_SC_IU_OfferReceivedCommentTxn @ID
												  ,@OfferReceivedComment
												  ,@SPUserID
												  ,@CompanyID

			IF (@IsOfferReceived = 1)
			BEGIN
				IF NOT EXISTS (SELECT
							1
						FROM [dbo].OfferReceivedInformation WITH (NOLOCK)
						WHERE OfferReceivedID = @OfferReceivedID)
				BEGIN
					IF (@OfferReceivedStartDate IS NOT NULL)
					BEGIN
						INSERT INTO [dbo].OfferReceivedInformation (OfferReceivedID
						, OfferReceivedStartDate
						, OfferReceivedEndDate
						, BillRateFromClient
						, PayRateToCandidate
						, PayRateTypeID
						, EmailForNegotiation
						, PhoneForNegotiation
						, WorkDuration
						, ClientHiringManagerID
						, AccountManagerID
						, CurrencyID
						, PayTypeID
						, CompanyID)
							VALUES (@ID, @OfferReceivedStartDate, @OfferReceivedEndDate, @BillRateFromClient, @PayRateToCandidate, @PayRateTypeID, @EmailForNegotiation, @PhoneForNegotiation, @WorkDuration, @ClientHiringManagerID, @AccountManagerID, @CurrencyID, @PayTypeID, @CompanyID);
						SET @OfferReceivedInformationID = IDENT_CURRENT('OfferReceivedInformation');
					END;
				END;
				ELSE
				BEGIN
					UPDATE [dbo].OfferReceivedInformation
					SET OfferReceivedID = @ID
					   ,OfferReceivedStartDate = @OfferReceivedStartDate
					   ,OfferReceivedEndDate = @OfferReceivedEndDate
					   ,BillRateFromClient = @BillRateFromClient
					   ,PayRateToCandidate = @PayRateToCandidate
					   ,PayRateTypeID = @PayRateTypeID
					   ,EmailForNegotiation = @EmailForNegotiation
					   ,PhoneForNegotiation = @PhoneForNegotiation
					   ,WorkDuration = @WorkDuration
					   ,ClientHiringManagerID = @ClientHiringManagerID
					   ,AccountManagerID = @AccountManagerID
					   ,CurrencyID = @CurrencyID
					   ,PayTypeID = @PayTypeID
					WHERE OfferReceivedID = @OfferReceivedID;

					SELECT
						@OfferReceivedInformationID = OfferReceivedInformationID
					FROM OfferReceivedInformation WITH (NOLOCK)
					WHERE OfferReceivedID = @OfferReceivedID;
				END;
			END;
		END;

		IF (@OfferReceivedID = 0)
		BEGIN
			EXEC [dbo].[Usp_SC_I_JobHistoryOverview] @MultipleSelectionID
													,'Offer - Extend (Review Pending)'
													,@UserID
													,@OfferReceivedComment;
		END;
		ELSE
		BEGIN
			EXEC [dbo].[Usp_SC_I_JobHistoryOverview] @MultipleSelectionID
													,'Offer- Sent'
													,@UserID
													,@OfferReceivedComment;
		END;
		EXEC [dbo].[Usp_SC_IU_SingleSelection] 6
											  , -- Offer Received Action Id      
											   @SelectionID
											   ,@CompanyID;

		SELECT
			@OfferReceivedInformationID;
		--COMMIT TRAN;      
		SET NOCOUNT OFF;
	END TRY
	BEGIN CATCH
		EXEC uspErrorHandling;
	--ROLLBACK TRAN;      
	END CATCH;
END;

GO

