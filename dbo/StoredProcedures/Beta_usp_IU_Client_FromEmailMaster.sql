

CREATE PROCEDURE [Beta_usp_IU_Client_FromEmailMaster]
	-- =============================================
-- Author :HARESH KYADA 
-- Create date	: 03/15/2022
-- Description	: Insert or update FromEmailMaster for individual client
-- =============================================
@FromEmailID INT = 0
,@Email VARCHAR(255) = NULL
,@ClientID INT=0
,@CreatedOrModifiedBy INT=0
,@IsActive BIT=0
,@CompanyID TINYINT=NULL

AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT
		
		DECLARE @ClientAccountTypeID INT=1 -- Rangam Consultants Inc.
		DECLARE @UserName VARCHAR(250)='spstaffing@rangam.com'
		DECLARE @Password VARCHAR(250)='5ggIG59jeP3LQjrxW+sIJFZ+4/Pm/jE2O40v0fSfsL6Ql2NAhYqjoLtnUucaAgsc'
		DECLARE @CompanyServerID INT=2 -- on dev when set based on productionID
		
		IF(@FromEmailID=0)
			BEGIN
				INSERT INTO [dbo].FromEmailMaster (
					Email
					,UserName
					,Password
					,CompanyServerID
					,IsActive
					,ClientAccountTypeID
					,CompanyID
					,IsClientEmail 
					)
				VALUES (
					 RTRIM(LTRIM(@Email))
					,RTRIM(LTRIM(@UserName))
					,RTRIM(LTRIM(@Password))
					,@CompanyServerID
					,@IsActive
					,@ClientAccountTypeID
					,@CompanyID 
					,1
					)

				SET @ID = IDENT_CURRENT('FromEmailMaster')
				
				INSERT INTO ClientFromEmailTxn(FromEmailID,ClientID)
				VALUES(@ID,@ClientID)
				
				INSERT INTO TableLog(TableName,DMLAction,RecordID,UserID,ActionDate,CompanyID)
				SELECT 'FromEmailMaster','INSERT',@ID,@CreatedOrModifiedBy,GETDATE(),@CompanyID
			END
		ELSE
			BEGIN
					UPDATE [dbo].FromEmailMaster
					SET Email = RTRIM(LTRIM(@Email))
						,IsActive = @IsActive						
					WHERE FromEmailID = @FromEmailID
					SET @ID = @FromEmailID
					INSERT INTO TableLog(TableName,DMLAction,RecordID,UserID,ActionDate,CompanyID)
					SELECT 'FromEmailMaster','UPDATE',@ID,@CreatedOrModifiedBy,GETDATE(),@CompanyID
			END		
		SELECT @ID
	END TRY
	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

