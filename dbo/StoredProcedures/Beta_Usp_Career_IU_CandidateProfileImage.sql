CREATE PROCEDURE [Beta_Usp_Career_IU_CandidateProfileImage]
    @CandidateID INT,
    @FileName NVARCHAR(255),
    @FileExtension NVARCHAR(10),
    @FileType NVARCHAR(50),
    @FileContent VARBINARY(MAX),
    @CompanyID INT
AS
BEGIN
    BEGIN TRY
        SET NOCOUNT ON;       
        IF EXISTS (SELECT 1 FROM CandidateProfileImage WHERE CandidateID = @CandidateID)
        BEGIN 
            UPDATE [dbo].CandidateProfileImage
            SET
                [FileName] = REPLACE(@FileName, ',', ''),
                FileExtension = @FileExtension,
                FileType = @FileType,
                FileContent = @FileContent,
                CreatedDate = GETDATE(),
                CompanyID = @CompanyID
            WHERE CandidateID = @CandidateID;
        END
        ELSE
        BEGIN
            INSERT INTO [dbo].CandidateProfileImage
            (
                CandidateID,
                [FileName],
                FileExtension,
                FileType,
                FileContent,
                CreatedDate,
                CompanyID
            )
            VALUES
            (
                @CandidateID,
                REPLACE(@FileName, ',', ''),
                @FileExtension,
                @FileType,
                @FileContent,
                GETDATE(),
                @CompanyID
            );
        END;

        SET NOCOUNT OFF;
    END TRY
    BEGIN CATCH
        EXEC dbo.uspErrorHandling;
        RETURN 0;
    END CATCH;
END;

GO

