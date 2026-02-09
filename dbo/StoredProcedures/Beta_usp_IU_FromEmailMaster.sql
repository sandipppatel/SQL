   
CREATE PROCEDURE [dbo].[Beta_usp_IU_FromEmailMaster]    
-- =============================================    
-- Author     : HARESH KYADA     
-- Create date: 09/13/2017    
-- Updated on : 29th April 2025 by Drashti Patel - Added IsPersonalEmail and pre-insert check    
-- Updated on : 1st October 2025 by Vaibhavi Raval - Added FromEmailID = 551 to protected list to prevent SA Staffing email update    
--             Also replaced IDENT_CURRENT with SCOPE_IDENTITY for session-safe ID capture    
-- =============================================    
-- Description: Insert or update FromEmailMaster for individual     
-- Parameters : Exec [Beta_usp_IU_FromEmailMaster]    
-- =============================================    

 @FromEmailID INT = 0    
,@Email VARCHAR(255) = NULL    
,@UserName VARCHAR(250) = NULL    
,@Password VARCHAR(255) = NULL    
,@CompanyServerID INT = 0    
,@IsActive BIT = 0    
,@UserID INT = 0    
,@ClientAccountTypeID INT = 0    
,@CreatedOrModifiedBy INT = 0    
,@CompanyID TINYINT = NULL    
,@IsPersonalEmail BIT = 0    

AS    
BEGIN    
    SET NOCOUNT ON;    
    SET XACT_ABORT ON;

    DECLARE @ID INT    

    BEGIN TRY    

        -- Basic validation
        IF (
            @Email IS NOT NULL AND @Email <> '' AND
            EXISTS (SELECT 1 FROM CompanyServerMaster WITH (NOLOCK) WHERE CompanyServerID = @CompanyServerID) AND
            EXISTS (SELECT 1 FROM ClientAccountType WITH (NOLOCK) WHERE ClientAccountTypeID = @ClientAccountTypeID)
        )
        BEGIN    

            -- If ID not passed, try to find one
            IF(@FromEmailID = 0)    
            BEGIN    
                SET @FromEmailID = (
                    SELECT TOP 1 FromEmailID 
                    FROM FromEmailMaster WITH (NOLOCK) 
                    WHERE Email = @Email AND IsPersonalEmail = @IsPersonalEmail
                )
            END    

            -- If not exists, INSERT
            IF NOT EXISTS (
                SELECT 1 FROM FromEmailMaster WITH (NOLOCK) WHERE FromEmailID = @FromEmailID
            )
            BEGIN    
                INSERT INTO [dbo].FromEmailMaster (
                     Email    
                    ,UserName    
                    ,Password    
                    ,CompanyServerID    
                    ,IsActive    
                    ,UserID    
                    ,ClientAccountTypeID    
                    ,CompanyID    
                    ,IsPersonalEmail    
                )    
                VALUES (
                     RTRIM(LTRIM(@Email))    
                    ,RTRIM(LTRIM(@UserName))    
                    ,RTRIM(LTRIM(@Password))    
                    ,@CompanyServerID    
                    ,@IsActive    
                    ,@UserID    
                    ,@ClientAccountTypeID    
                    ,@CompanyID    
                    ,@IsPersonalEmail
                )    

                SET @ID = SCOPE_IDENTITY(); -- safer than IDENT_CURRENT    
                INSERT INTO TableLog(TableName, DMLAction, RecordID, UserID, ActionDate, CompanyID)    
                SELECT 'FromEmailMaster', 'INSERT', @ID, @CreatedOrModifiedBy, GETDATE(), @CompanyID    
            END    
            ELSE    
            BEGIN    
                -- Update only if not system reserved (1-6, 551)
                IF @FromEmailID NOT IN (1, 2, 3, 4, 5, 6, 551)
                BEGIN
                    UPDATE [dbo].FromEmailMaster    
                    SET 
                         Email = RTRIM(LTRIM(@Email))    
                        ,UserName = RTRIM(LTRIM(@UserName))    
                        ,Password = RTRIM(LTRIM(@Password))    
                        ,CompanyServerID = @CompanyServerID    
                        ,IsActive = @IsActive    
                        ,UserID = @UserID    
                        ,ClientAccountTypeID = @ClientAccountTypeID    
                        ,CompanyID = @CompanyID    
                        ,IsPersonalEmail = @IsPersonalEmail    
                    WHERE FromEmailID = @FromEmailID    

                    SET @ID = @FromEmailID    
                    INSERT INTO TableLog(TableName, DMLAction, RecordID, UserID, ActionDate, CompanyID)    
                    SELECT 'FromEmailMaster', 'UPDATE', @ID, @CreatedOrModifiedBy, GETDATE(), @CompanyID    
                END
            END    
        END    

        -- Return ID back
        SELECT @ID    

    END TRY    
    BEGIN CATCH    
        EXEC dbo.Usperrorhandling    
    END CATCH    
END

GO

