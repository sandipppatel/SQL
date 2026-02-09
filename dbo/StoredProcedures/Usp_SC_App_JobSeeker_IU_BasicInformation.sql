
CREATE PROCEDURE [Usp_SC_App_JobSeeker_IU_BasicInformation]
-- =============================================
-- Author		: Toseef
-- Create date	: 28 Nov 2023
-- Description	: Insert or Update job seeker basic information
-- =============================================
@CandidateID INT=0
,@FirstName VARCHAR(50)=NULL
,@MiddleName VARCHAR(30)=NULL
,@LastName VARCHAR(50)=NULL
,@Birthdate DATETIME=NULL
,@Mobile VARCHAR(20)=NULL
,@Email VARCHAR(255)=NULL
,@Address1 VARCHAR(200)=NULL
,@CountryID INT=0
,@ZIPCode VARCHAR(8)=NULL
,@IsEmail BIT=0
,@IsPhone BIT=0
,@IsSMS BIT=0
,@ContactName VARCHAR(100)=NULL
,@ContactNumber VARCHAR(20)=NULL
,@RelationshipOfContact VARCHAR(50)=NULL
,@CandidateSourceMasterID INT=15 -- SourceAbled Portal -- required to changed based on database envirement
,@CompanyID INT = 1
,@Over18Age BIT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY		
        EXEC Usp_SC_JobSeeker_IU_BasicInformation
                @CandidateID = @CandidateID
                ,@FirstName = @FirstName
                ,@MiddleName = @MiddleName
                ,@LastName = @LastName
                ,@Password = NULL
                ,@Birthdate = @Birthdate
                ,@Mobile = @Mobile
                ,@Email = @Email
                ,@Address1 = @Address1
                ,@CountryID = @CountryID
                ,@ZIPCode = @ZIPCode
                ,@IsEmail = @IsEmail
                ,@IsPhone = @IsPhone
                ,@IsSMS = @IsSMS
                ,@ContactName = @ContactName
                ,@ContactNumber = @ContactNumber
                ,@RelationshipOfContact = @RelationshipOfContact
                ,@CandidateSourceMasterID = @CandidateSourceMasterID
                ,@CompanyID = @CompanyID
                ,@Over18Age = @Over18Age;
    END TRY
    BEGIN CATCH
        EXEC uspErrorHandling;
        SELECT * FROM dbo.UDF_GetSPStatusAndMessage(0,215);
    END CATCH;
    SET NOCOUNT OFF;
END;

GO

