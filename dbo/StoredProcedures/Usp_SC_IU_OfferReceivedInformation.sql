
CREATE PROCEDURE [Usp_SC_IU_OfferReceivedInformation]
--=================================================
-- Author		: Aravindhan 
-- Created On	: 08 SEP 2022
-- Description	: Insert or update Offer Received Information
--=================================================
@OfferReceivedID INT=0
,@IsOfferReceived BIT
--,@OfferReceivedComment NVARCHAR(MAX) = NULL
,@OfferReceivedStartDate DATETIME=NULL
,@OfferReceivedEndDate DATETIME=NULL
,@BillRateFromClient NUMERIC(9,2)=NULL
,@PayRateToCandidate NUMERIC(9,2)=NULL
,@PayRateTypeID INT=0
,@UserID INT=0
--,@SelectionID INT=0
,@EmailForNegotiation VARCHAR(255)=NULL
,@PhoneForNegotiation VARCHAR(15)=NULL
,@WorkDuration INT=NULL
,@ClientHiringManagerID INT=NULL
,@AccountManagerID INT=NULL
,@CurrencyID INT=NULL
,@PayTypeID INT=NULL
AS
     BEGIN
         BEGIN TRY
             ---SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
             SET NOCOUNT ON; 
             --BEGIN TRAN;
			IF(@OfferReceivedEndDate IS NULL)
				BEGIN
					IF (@WorkDuration IS NOT NULL)
						BEGIN
							IF (@OfferReceivedStartDate IS NOT NULL)
								BEGIN
									SET @OfferReceivedEndDate=DATEADD(Month,@WorkDuration,@OfferReceivedStartDate)
								END
						END
				END
			DECLARE @OfferReceivedInformationID INT=0
                         	
									 
                     IF(@IsOfferReceived = 1)
                         BEGIN
                             IF NOT EXISTS ( SELECT 1  FROM [dbo].OfferReceivedInformation WITH (NOLOCK) WHERE OfferReceivedID = @OfferReceivedID)
                                 BEGIN
                                     IF(@OfferReceivedStartDate IS NOT NULL)
                                         BEGIN
                                   INSERT INTO [dbo].OfferReceivedInformation
                                             (	
												--OfferReceivedID
												 OfferReceivedStartDate
												,OfferReceivedEndDate
												,BillRateFromClient
												,PayRateToCandidate
												,PayRateTypeID
												,EmailForNegotiation
												,PhoneForNegotiation
												,WorkDuration
												,ClientHiringManagerID
												,AccountManagerID
												,CurrencyID
												,PayTypeID
                                             )
                                             VALUES
                                             (
												
												@OfferReceivedStartDate
												,@OfferReceivedEndDate
												,@BillRateFromClient
												,@PayRateToCandidate
												,@PayRateTypeID
												,@EmailForNegotiation
												,@PhoneForNegotiation
												,@WorkDuration
												,@ClientHiringManagerID
												,@AccountManagerID
												,@CurrencyID
												,@PayTypeID
                                             );
											 SET @OfferReceivedInformationID=IDENT_CURRENT('OfferReceivedInformation');
                                         END;
                                 END;
                             ELSE
                                 BEGIN
                                     UPDATE [dbo].OfferReceivedInformation
                                       SET
											
											OfferReceivedStartDate = @OfferReceivedStartDate
											,OfferReceivedEndDate = @OfferReceivedEndDate
											,BillRateFromClient = @BillRateFromClient
											,PayRateToCandidate = @PayRateToCandidate
											,PayRateTypeID = @PayRateTypeID
											,EmailForNegotiation=@EmailForNegotiation
											,PhoneForNegotiation=@PhoneForNegotiation
											,WorkDuration=@WorkDuration
											,ClientHiringManagerID=@ClientHiringManagerID
											,AccountManagerID=@AccountManagerID
											,CurrencyID=@CurrencyID
											,PayTypeID=@PayTypeID
                                     WHERE OfferReceivedID = @OfferReceivedID;

									 SELECT @OfferReceivedInformationID=OfferReceivedInformationID  FROM OfferReceivedInformation WITH(NOLOCK) 
									 WHERE OfferReceivedID = @OfferReceivedID;
                                 END;
                         END;                     
              
             SELECT @OfferReceivedInformationID;
             --COMMIT TRAN;
             SET NOCOUNT OFF;
         END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;
             --ROLLBACK TRAN;
         END CATCH;
     END;

GO

