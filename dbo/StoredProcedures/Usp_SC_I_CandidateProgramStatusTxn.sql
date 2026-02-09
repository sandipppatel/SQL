CREATE PROCEDURE [dbo].[Usp_SC_I_CandidateProgramStatusTxn]  
-- =============================================  
-- Author:        Suchit Khunt  
-- Create date:   11.12.2025  
-- Description:   Add candidate program status  
-- EXEC Usp_SC_I_CandidateProgramStatusTxn 1, 1, '2025-12-11', 'N/A', 1  
-- =============================================  
@CandidateProgramStatusMasterID AS INT = 0,  
@CandidateID AS INT = 0,  
@StatusDate AS DATETIME = NULL,  
@Comment AS VARCHAR(MAX) = NULL,  
@UserID AS INT = NULL  
AS  
BEGIN  
    SET NOCOUNT ON;  
  
    BEGIN TRY  
        BEGIN TRANSACTION;  
  
        ---------------------------------------------------------------------  
        -- 1. Deactivate existing active status for the same candidate   
        --    and same status master (if required).  
        ---------------------------------------------------------------------  
        UPDATE CPS  
        SET   
            CPS.IsActive = 0,  
            CPS.UpdatedDate = GETDATE(),  
            CPS.UpdatedBy = @UserID  
        FROM CandidateProgramStatusTxn CPS  
        WHERE   
            CPS.CandidateID = @CandidateID   
            AND CPS.IsActive = 1;   

        ---------------------------------------------------------------------  
        -- 2. Insert new status transaction  
        ---------------------------------------------------------------------  
        INSERT INTO [dbo].[CandidateProgramStatusTxn]  
        (  
            [CandidateProgramStatusMasterID],  
            [CandidateID],  
            [StatusDate],  
            [Comment],  
            [IsActive],  
            [CreatedDate],  
            [CreatedBy]  
        )  
        VALUES  
        (  
            @CandidateProgramStatusMasterID,  
            @CandidateID,  
            @StatusDate,  
            @Comment,  
            1,                   
            GETDATE(),  
            @UserID  
        );  
  
        COMMIT TRANSACTION;  
  
        SELECT IDENT_CURRENT('CandidateProgramStatusTxn');  
		
		DECLARE @IneligibleFlagID INT  = (
		        SELECT TOP 1 CAST(KeyValue AS INT)
		        FROM AppConfig
		        WHERE KeyText = 'Rangamworks.Flag.Ineligible'
		    );

		DECLARE @InReviewFlagID INT  = (
		        SELECT TOP 1 CAST(KeyValue AS INT)
		        FROM AppConfig
		        WHERE KeyText = 'Rangamworks.Flag.InReview'
		    );

	   DECLARE @EligibleFlagID INT  = (
		        SELECT TOP 1 CAST(KeyValue AS INT)
		        FROM AppConfig
		        WHERE KeyText = 'Rangamworks.Flag.Eligible'
		    );
		 
		DELETE FROM CandidateFlag WHERE @CandidateID = @CandidateID AND FlagID IN (@IneligibleFlagID, @InReviewFlagID, @EligibleFlagID);

		DECLARE @FlagID INT = 0;
		
		IF (
		    @CandidateProgramStatusMasterID = (
		        SELECT TOP 1 CAST(KeyValue AS INT)
		        FROM AppConfig
		        WHERE KeyText = 'CandidateProgramStatus.Ineligible'
		    )
		)
		BEGIN
		    SET @FlagID = (
		        SELECT TOP 1 CAST(KeyValue AS INT)
		        FROM AppConfig
		        WHERE KeyText = 'Rangamworks.Flag.Ineligible'
		    );
		END;
		ELSE IF (
		    @CandidateProgramStatusMasterID = (
		        SELECT TOP 1 CAST(KeyValue AS INT)
		        FROM AppConfig
		        WHERE KeyText = 'CandidateProgramStatus.InReview'
		    )
		)
		BEGIN
		    SET @FlagID = (
		        SELECT TOP 1 CAST(KeyValue AS INT)
		        FROM AppConfig
		        WHERE KeyText = 'Rangamworks.Flag.InReview'
		    );
		END;
		ELSE IF (
		    @CandidateProgramStatusMasterID = (
		        SELECT TOP 1 CAST(KeyValue AS INT)
		        FROM AppConfig
		        WHERE KeyText = 'CandidateProgramStatus.Eligible'
		    )
		)
		BEGIN
		    SET @FlagID = (
		        SELECT TOP 1 CAST(KeyValue AS INT)
		        FROM AppConfig
		        WHERE KeyText = 'Rangamworks.Flag.Eligible'
		    );
		END;
		
		INSERT INTO CandidateFlag
		(
		    CandidateID,
		    FlagID,
		    CreatedDate
		)
		VALUES
		(
		    @CandidateID,
		    @FlagID,
		    GETDATE()
		);


    END TRY  
    BEGIN CATCH  
        IF @@TRANCOUNT > 0  
            ROLLBACK TRANSACTION;  
  
        EXEC uspErrorHandling;  
    END CATCH;  
  
    SET NOCOUNT OFF;  
END

GO

