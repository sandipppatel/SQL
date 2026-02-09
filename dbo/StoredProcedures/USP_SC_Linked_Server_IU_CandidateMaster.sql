
  
CREATE PROCEDURE[dbo].[USP_SC_Linked_Server_IU_CandidateMaster]  
-- =============================================  
-- Author:        Suchit Khunt  
-- Create date:   2024-09-04  
-- Description:   Clone the candidate master data  
-- Usage:         EXEC USP_SC_Linked_Server_IU_CandidateMaster  
-- =============================================  
(  
    @LinkID UNIQUEIDENTIFIER = NULL,  
    @FirstName VARCHAR(50) = NULL,  
    @MiddleName VARCHAR(50) = NULL,  
    @LastName VARCHAR(50) = NULL,  
    @Email VARCHAR(255) = NULL,  
    @PasswordHashEncoded VARCHAR(MAX) = NULL,  
    @Salt VARBINARY = NULL,  
    @Mobile VARCHAR(15) = NULL,  
    @CandidateCode VARCHAR(10) = NULL,  
    @CountryID INT = NULL,  
    @CityID INT = NULL,  
    @CandidateID INT OUTPUT  
)  
AS  
BEGIN  
    SET NOCOUNT ON;  
  
    BEGIN TRY  
        IF NOT EXISTS (  
            SELECT TOP 1 CandidateID  
            FROM CandidateMaster WITH (NOLOCK)  
            WHERE Email = @Email  
        )  
        BEGIN  
            INSERT INTO CandidateMaster (  
                LinkID, FirstName, MiddleName, LastName, Email,   
                PasswordHashEncoded, Salt, Mobile, CandidateCode,   
                CountryID, CityID ,ProfileUpdatedOn
            )  
            VALUES (  
                @LinkID, @FirstName, @MiddleName, @LastName, @Email,   
                @PasswordHashEncoded, @Salt, @Mobile, @CandidateCode,   
                @CountryID, @CityID, GETDATE()
            );  
  
            SET @CandidateID = IDENT_CURRENT('CandidateMaster');  
        END;  
    END TRY  
    BEGIN CATCH  
        IF @@TRANCOUNT > 0  
            ROLLBACK TRANSACTION;  
  
        EXEC uspErrorHandling;  
    END CATCH;  
  
    SET NOCOUNT OFF;  
END;

GO

