

CREATE PROCEDURE [USP_AI_InsertInto_CandidateCategory]
--==========================================================
-- Author          : Jeevanshu Dua
-- Create date     : Feb 23 2023
-- Description     : Insert into CandidateCategory table
-- Parameters      : @CandidateID INT,
--                   @PrimaryCategory INT,
--                   @SecondaryCategory INT,
--                   @TertiaryCategory INT
--==========================================================
-- Change History 
-- SR.No    Changed By        Date         Reason
--==========================================================
    @CandidateID INT,
    @PrimaryCategoryID INT,
    @SecondaryCategoryID INT,
    @TertiaryCategoryID INT
AS
BEGIN
    BEGIN TRY
        SET NOCOUNT ON;
        
        DECLARE @CandidateCategoryID INT = 0;
        
        IF NOT EXISTS (SELECT 1 FROM dbo.CandidateCategory WITH (NOLOCK) WHERE CandidateID = @CandidateID)
        BEGIN
            INSERT INTO dbo.CandidateCategory
                (
                    
                    CandidateID,
                    PrimaryCategoryID,
                    SecondaryCategoryID,
                    TertiaryCategoryID
                )
            VALUES
                (
                    @CandidateID,
                    @PrimaryCategoryID,
                    @SecondaryCategoryID,
                    @TertiaryCategoryID
                );
            
            SET @CandidateCategoryID = IDENT_CURRENT('CandidateCategory');
        END
        ELSE
        BEGIN
            UPDATE dbo.CandidateCategory
            SET
                PrimaryCategoryID = @PrimaryCategoryID,
                SecondaryCategoryID = @SecondaryCategoryID,
                TertiaryCategoryID = @TertiaryCategoryID
            WHERE CandidateID = @CandidateID;
            
            SET @CandidateCategoryID = (SELECT CandidateCategoryID FROM CandidateCategory WHERE CandidateID = @CandidateID);
        END
        
        
    END TRY
    BEGIN CATCH
        EXEC dbo.uspErrorHandling;
    END CATCH;
END;

GO

