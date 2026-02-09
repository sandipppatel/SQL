CREATE PROCEDURE [Usp_IU_ClientDiscount]
	-- =============================================
	-- Author: HARESH KYADA
	-- Create date	: 25-Jan-16
	-- Description	: Insert or update ClientDiscount for individual 
	/*Parameters	: Exec [Usp_IU_ClientDiscount] 
*/
	-- =============================================
	@ClientDiscountID INT = 0
	,@DiscountTypeID INT = 0
	,@ClientID INT = 0
	,@DiscountPercentage NUMERIC(18, 4) = 0
	,@CreatedOrModifiedBy INT = 0	
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT
		SET @DiscountPercentage =CASE WHEN isnull(@DiscountPercentage,0)>1 THEN 
				isnull(@DiscountPercentage,0)/100
			ELSE 
				isnull(@DiscountPercentage,0)
			END
		IF (
				@DiscountTypeID <> 0
				AND @DiscountTypeID IS NOT NULL
				AND @ClientID <> 0
				AND @ClientID IS NOT NULL
				AND @DiscountPercentage <> 0
				AND @DiscountPercentage IS NOT NULL				
				)
		BEGIN
			IF (@ClientDiscountID=0 OR
					NOT EXISTS (
						SELECT 1
						FROM ClientDiscount WITH (NOLOCK)
						WHERE ClientDiscountID = @ClientDiscountID
						)
					)
			BEGIN
				INSERT INTO [dbo].ClientDiscount (
					DiscountTypeID
					,ClientID
					,DiscountPercentage
					,CreatedBy
					,CreatedDate
					)
				VALUES (
					@DiscountTypeID
					,@ClientID
					,@DiscountPercentage
					,@CreatedOrModifiedBy
					,GETDATE()
					)

				SET @ID = IDENT_CURRENT('ClientDiscount')
			END
			ELSE
			BEGIN
				UPDATE [dbo].ClientDiscount
				SET DiscountTypeID = @DiscountTypeID
					,ClientID = @ClientID
					,DiscountPercentage = @DiscountPercentage
					,ModifiedBy = @CreatedOrModifiedBy
					,ModifiedDate = GETDATE()
				WHERE ClientDiscountID = @ClientDiscountID

				SET @ID = @ClientDiscountID
			END
		END

		SELECT @ID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

