CREATE PROCEDURE [dbo].[usp_IU_CandidateMaster]
@CandidateID INT=0,
@Prefix VARCHAR (10)=NULL, 
@FirstName VARCHAR (50)=NULL, 
@MiddleName VARCHAR (30)=NULL, 
@LastName VARCHAR (50)=NULL, 
@SSN VARCHAR (250)=NULL, 
@Birthdate DATETIME=NULL, 
@Email VARCHAR (255)=NULL, 
@Relocation BIT=0, 
@VerifiedByEmail BIT=0, 
@AdditionalInfo VARCHAR (MAX)=NULL, 
@ProfileUpdatedOn DATETIME=NULL, 
@Password NVARCHAR (100)=NULL, 
@Home VARCHAR (15)=NULL, 
@Mobile VARCHAR (15)=NULL, 
@Work VARCHAR (15)=NULL, 
@Extension VARCHAR (10)=NULL, 
@Fax VARCHAR (15)=NULL, 
@OtherPhone VARCHAR (15)=NULL, 
@CreatedOrModifiedBy INT=0, 
@IsRAR BIT=0, 
@CountryID INT=1, 
@ID INT OUTPUT
AS
BEGIN
    BEGIN TRY
        SET NOCOUNT ON;

		IF @CountryID = 0
			SET @CountryID = NULL
        
		SELECT @CandidateID = CandidateID
        FROM   CandidateMaster AS cand WITH (NOLOCK)
        WHERE  (Email = CASE WHEN @Email <> ''
                                  AND @Email IS NOT NULL THEN @Email END
                OR Mobile = CASE WHEN @Mobile <> ''
                                      AND @Mobile IS NOT NULL THEN @Mobile END
                OR Mobile = CASE WHEN @Home <> ''
                                      AND @Home IS NOT NULL THEN @Home END
                OR Home = CASE WHEN @Home <> ''
                                    AND @Home IS NOT NULL THEN @Home END
                OR Home = CASE WHEN @Mobile <> ''
                                    AND @Mobile IS NOT NULL THEN @Mobile END)
               AND CandidateID <> @CandidateID;
        IF (@CandidateID = 0
            OR @CandidateID IS NULL)
            BEGIN
                INSERT  INTO [dbo].[CandidateMaster] (Prefix, FirstName, MiddleName, LastName, SSN, Birthdate, Email, Relocation, VerifiedByEmail, AdditionalInfo, ProfileUpdatedOn, Password, Fax, Mobile, Home, WORK, WorkExt, CreatedBy, CreatedDate, ModifiedBy, ModifiedDate, CountryID, IsRAR)
                VALUES                              (@Prefix, RTRIM(LTRIM(@FirstName)), RTRIM(LTRIM(@MiddleName)), RTRIM(LTRIM(@LastName)), RTRIM(LTRIM(@SSN)), @Birthdate, RTRIM(LTRIM(LOWER(@Email))), @Relocation, @VerifiedByEmail, @AdditionalInfo, GETDATE(), @Password, @Fax, @Mobile, @Home, @Work, @Extension, @CreatedOrModifiedBy, GETDATE(), @CreatedOrModifiedBy, GETDATE(), @CountryID, @IsRAR);
                SET @ID = IDENT_CURRENT('CandidateMaster');
            END
        ELSE
            BEGIN
                UPDATE [dbo].[CandidateMaster]
                SET    Prefix           = RTRIM(LTRIM(@Prefix)),
                       FirstName        = RTRIM(LTRIM(@FirstName)),
                       MiddleName       = RTRIM(LTRIM(@MiddleName)),
                       LastName         = RTRIM(LTRIM(@LastName)),
                       SSN              = RTRIM(LTRIM(@SSN)),
                       Birthdate        = @Birthdate,
                       Email            = RTRIM(LTRIM(LOWER(@Email))),
                       VerifiedByEmail  = @VerifiedByEmail,
                       ProfileUpdatedOn = GETDATE(),
                       Home             = @Home,
                       Mobile           = @Mobile,
                       WORK             = @Work,
                       WorkExt          = @Extension,
                       Fax              = @Fax,
                       ModifiedBy       = @CreatedOrModifiedBy,
                       ModifiedDate     = GETDATE(),
                       CountryID        = @CountryID,
                       IsRAR            = @IsRAR
                WHERE  CandidateID = @CandidateID;
                SET @ID = @CandidateID;
            END
        SELECT @ID;
    END TRY
    BEGIN CATCH
        EXECUTE dbo.uspErrorHandling ;
    END CATCH
END

GO

