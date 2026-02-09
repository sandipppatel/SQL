CREATE PROCEDURE [Beta_usp_IU_CandidateOtherTab]  
-- =============================================  
-- Author  : Sweta Rana  
-- Create date : 04/04/2020  
-- Description : Insert or update survey from candidate Other Tab  
-- Parameters : Exec [Beta_usp_IU_CandidateOtherTab] .................  
--Modify By : Haresh Kyada
--Date : 11 NOV 2024
-- =============================================  
@CandidateID INT = 0,  
@UserID INT = 0,  
@CompanyID TINYINT = 0,  
@Candidatedetails BETA_RCHILLIDETAILSTYPE READONLY  
AS  
BEGIN  
    BEGIN TRY  
        SET NOCOUNT ON;  
        DECLARE @ID INT = 0;

        BEGIN TRANSACTION;

        -- Using MERGE for efficient insert or update
        MERGE INTO CandidateRchilliDetailsTxn AS targets
        USING @Candidatedetails AS sources
        ON targets.RchilliDetailsTypeID = sources.RchilliDetailsTypeID 
           AND targets.CandidateID = @CandidateID
        WHEN MATCHED THEN
            UPDATE SET targets.RchilliDetailsText = sources.RchilliDetailsText
        WHEN NOT MATCHED THEN
            INSERT (RchilliDetailsText, CandidateID, RchilliDetailsTypeID, UserID, CreatedOrModifiedDate, CompanyID)
            VALUES (sources.RchilliDetailsText, @CandidateID, sources.RchilliDetailsTypeID, @UserID, GETDATE(), @CompanyID);

        -- Get the last inserted or updated ID
        SELECT @ID = CandidateRchilliDetailsTxnID
        FROM CandidateRchilliDetailsTxn
        WHERE CandidateID = @CandidateID;

        COMMIT TRANSACTION;

        SELECT @ID;

    END TRY  
    BEGIN CATCH  
        ROLLBACK TRANSACTION;  
        -- Error handling with specific error details
        EXEC dbo.Usperrorhandling;  
    END CATCH;
END;

GO

