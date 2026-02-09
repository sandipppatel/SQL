

CREATE PROCEDURE [Beta_USP_AI_IU_CandidateMaster]  
-- =============================================  
-- Author  : Haresh Kyada  
-- Create date : 28-10-2017   
-- Description : Insert/update Candidate master  
-- =============================================  
-- Change History  
--Sr,No   Name                 Date           CAB ID/Reason   Changes   
-- 1.     Anugrah Shrivastava 18 Aug 2023     Avoid setting NULL values during update  
-- 2.     Anugrah Shrivastava 26 Nov 2023     Avoid overwriting existing values in table  
-- 3.     Sunil Jadhav        06 Dec 2023     Always update ProfileUpdatedOn  
-- 4.     ChatGPT             08 Apr 2025     Fix duplicate ID issue in parallel inserts  
-- 3.     Sunil Jadhav        08 Apr 2025     Added transaction lock  
-- =============================================   

@CandidateID INT = 0,  
@Prefix VARCHAR(10) = NULL,  
@FirstName VARCHAR(50) = NULL,  
@MiddleName VARCHAR(30) = NULL,  
@LastName VARCHAR(50) = NULL,  
@SSN VARCHAR(250) = NULL,  
@Birthdate DATETIME = NULL,  
@Email VARCHAR(255) = NULL,  
@Relocation BIT = 0,  
@VerifiedByEmail BIT = 0,  
@AdditionalInfo VARCHAR(MAX) = NULL,  
@ProfileUpdatedOn DATETIME = NULL,  
@Password NVARCHAR(100) = NULL,  
@Home VARCHAR(15) = NULL,  
@Mobile VARCHAR(15) = NULL,  
@Work VARCHAR(15) = NULL,  
@Extension VARCHAR(10) = NULL,  
@Fax VARCHAR(15) = NULL,  
@OtherPhone VARCHAR(15) = NULL,  
@CreatedOrModifiedBy INT = 0,  
@IsRAR BIT = 0,  
@CountryID INT = 1,  
@companyID INT = NULL,  
@ID INT OUTPUT  

AS  
BEGIN  
    BEGIN TRY  
        SET NOCOUNT ON;  

        IF (@companyID IS NULL OR @companyID = 0)  
            SET @companyID = 1  

        IF (@CountryID = 0)  
            SET @CountryID = 1  

        BEGIN TRANSACTION  

        IF (@CandidateID = 0 OR @CandidateID IS NULL)  
        BEGIN -- Insert record  
            INSERT INTO [dbo].[CandidateMaster] (  
                Prefix, FirstName, MiddleName, LastName, SSN, Birthdate, Email,  
                VerifiedByEmail, AdditionalInfo, ProfileUpdatedOn, Password,  
                Mobile, Home, WORK, WorkExt, IsRAR,  
                CreatedBy, CreatedDate, ModifiedBy, ModifiedDate,  
                CompanyID, EmployeeSID, CountryID  
            )  
            VALUES (  
                @Prefix, RTRIM(LTRIM(@FirstName)), RTRIM(LTRIM(@MiddleName)), RTRIM(LTRIM(@LastName)),  
                RTRIM(LTRIM(@SSN)), @Birthdate, RTRIM(LTRIM(LOWER(@Email))),  
                @VerifiedByEmail, @AdditionalInfo, GETDATE(), @Password,  
                @Mobile, @Home, @Work, NULL, @IsRAR,  
                @CreatedOrModifiedBy, GETDATE(), @CreatedOrModifiedBy, GETDATE(),  
                @companyID, NULL, @CountryID  
            )  

            SET @ID = SCOPE_IDENTITY() -- ✅ Session-safe identity retrieval  
        END  
        ELSE  
        BEGIN -- Update record  
            UPDATE [dbo].[CandidateMaster]  
            SET Prefix = ISNULL(Prefix, RTRIM(LTRIM(@Prefix))),  
                FirstName =  RTRIM(LTRIM(@FirstName)),  
                MiddleName =  RTRIM(LTRIM(@MiddleName)),  
                LastName =  RTRIM(LTRIM(@LastName)),  
                SSN = ISNULL(SSN, RTRIM(LTRIM(@SSN))),  
                Birthdate = ISNULL(Birthdate, @Birthdate),  
                Email = ISNULL(Email, RTRIM(LTRIM(LOWER(@Email)))),  
                VerifiedByEmail = ISNULL(VerifiedByEmail, @VerifiedByEmail),  
                ProfileUpdatedOn = GETDATE(),  
                Home = ISNULL(Home, REPLACE(@Home, '-', '')),  
                Mobile = ISNULL(Mobile, REPLACE(@Mobile, '-', '')),  
                WORK = ISNULL(WORK, REPLACE(@Work, '-', '')),  
                WorkExt = ISNULL(WorkExt, @Extension),  
                Fax = ISNULL(Fax, @Fax),  
                ModifiedBy = ISNULL(ModifiedBy, @CreatedOrModifiedBy),  
                ModifiedDate = GETDATE(),  
                IsRAR = ISNULL(IsRAR, @IsRAR),  
                CountryID = ISNULL(CountryID, @CountryID)  
            WHERE CandidateID = @CandidateID  

            SET @ID = @CandidateID  
        END  

        COMMIT TRANSACTION  
        SELECT @ID  
    END TRY  
    BEGIN CATCH  
        IF @@TRANCOUNT > 0  
            ROLLBACK TRANSACTION  
        EXEC dbo.uspErrorHandling  
    END CATCH  
END

GO

