CREATE PROCEDURE [Beta_Usp_IU_ClientLocationSalaryTxn]
	-- =============================================
	-- Author: Shailesh Desai
	-- Create date	: 16-JAN-2023
	-- Description	: Insert or update ClientLocationSalaryTxn for individual 
	/*Parameters	: Exec [Beta_Usp_IU_ClientLocationSalaryTxn] 
*/
	-- =============================================
	@ClientLocationSalaryTxnID INT = 0	
	--,@ClientID INT = 0
	,@StateID INT = 0
	,@CityID INT = 0
	,@ISSalaryVisible BIT=0	
	,@CreatedOrModifiedBy INT = 0	
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;
		if @CityID is null begin
		set @CityID = 0
		end 
		if @StateID is null begin
		set @StateID = 0
		end 
		DECLARE @ID INT
		IF ((@ClientLocationSalaryTxnID=0 OR
					NOT EXISTS
					 (
						SELECT 1
						FROM ClientLocationSalaryTxn WITH (NOLOCK)
						WHERE ClientLocationSalaryTxnID = @ClientLocationSalaryTxnID
						)
						
						) and 
						 (
						SELECT count(*)
						FROM ClientLocationSalaryTxn WITH (NOLOCK)
						WHERE StateID = @StateID and CityID = @CityID
						)=0
					)
			BEGIN
				INSERT INTO [dbo].ClientLocationSalaryTxn (
					--ClientID
					 StateID
					,CityID
					,ISSalaryVisible
					,CreateBy
					,CreatedDate					
					)
				VALUES (
					--@ClientID
					 @StateID
					,@CityID
					,@ISSalaryVisible					
					,@CreatedOrModifiedBy
					,GETDATE()								
					)

				SET @ID = IDENT_CURRENT('ClientLocationSalaryTxn')
			END
		ELSE
			BEGIN
				
				if @ClientLocationSalaryTxnID = 0 and exists (SELECT 1
						FROM ClientLocationSalaryTxn WITH (NOLOCK)
						WHERE StateID = @StateID and CityID = @CityID)
						begin
						set @ClientLocationSalaryTxnID = (SELECT top 1 ClientLocationSalaryTxnID
						FROM ClientLocationSalaryTxn WITH (NOLOCK)
						WHERE StateID = @StateID and CityID = @CityID)
						end 


						UPDATE [dbo].ClientLocationSalaryTxn
							 --ClientID = @ClientID
						 SET StateID = @StateID
							,CityID = @CityID
							,ISSalaryVisible = @ISSalaryVisible
							,ModifiedBy = @CreatedOrModifiedBy
							,ModifiedDate = GETDATE()							
						WHERE ClientLocationSalaryTxnID = @ClientLocationSalaryTxnID					

				SET @ID = @ClientLocationSalaryTxnID
			END
		
		SELECT @ID

	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

