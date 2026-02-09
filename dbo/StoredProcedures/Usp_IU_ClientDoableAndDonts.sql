

CREATE PROCEDURE [Usp_IU_ClientDoableAndDonts]
	-- =============================================
	-- Author		: SANDIP PATEL
	-- Create date	: 18-05-2016
	-- Description	: Insert or update ClientDoableAndDonts for individual 
	/* Parameters	: Exec [Usp_IU_ClientDoableAndDonts] 0, 10, 'test', 12, Getdate(), 1
	*/
	-- =============================================
@ClientDoableAndDontsID	 int = 0,
@ClientID INT = 0, 
@Note varchar(MAX) = '',
@CreatedBy  int = 0,
--@CurrentDate datetime = null,
@IsDoable bit = 0

AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT
		
		IF (@ClientID <> '' 
			AND @ClientID IS NOT NULL 
			AND EXISTS (SELECT 1 FROM ClientMaster WITH(NOLOCK) WHERE ClientID = @ClientID))
		BEGIN		
			IF (@ClientDoableAndDontsID = 0 OR NOT EXISTS (SELECT 1 FROM ClientDoableAndDonts WITH(NOLOCK) WHERE ClientDoableAndDontsID= @ClientDoableAndDontsID))
			BEGIN
				INSERT INTO [dbo].[ClientDoableAndDonts]
					   ([ClientID]
					   ,[Note]
					   ,[CreatedBy]
					   ,[CurrentDate]
					   ,[IsDoable])
				 VALUES
					   (@ClientID
					   ,@Note
					   ,@CreatedBy
					   ,GETDATE()
					   ,@IsDoable)
 

				SET @ID = IDENT_CURRENT('ClientDoableAndDonts')
			END
			ELSE
			BEGIN
			
				UPDATE  [dbo].[ClientDoableAndDonts]
				   SET [ClientID] = @ClientID
					  ,[Note] = @Note
					  ,[CreatedBy] = @CreatedBy
					  --,[CurrentDate] = @CurrentDate
					  ,[IsDoable] = @IsDoable
				 WHERE  ClientDoableAndDontsID = @ClientDoableAndDontsID
 

				SET @ID = @ClientDoableAndDontsID
			END			
		END
	SELECT @ID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

