

CREATE PROCEDURE [usp_IU_SearchQueryLog]
-- =============================================
-- Author		: Sandip Patel
-- Create date	: 18-07-2019
-- Description	: Insert Search Query Log For tracking the Searching History.
-- Parameters	: Exec [usp_IU_SearchQueryLog] 
-- =============================================
@SearchQueryLogId [int] = 0,
@StoredProcName [varchar](200) = '',
@SearchString [varchar](4000) = '',
@UserID INT = 0 
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT
		BEGIN TRAN

		IF(@SearchQueryLogId = 0 and @SearchString Is not null)
		BEGIN
				INSERT INTO [dbo].SearchQueryLog (
					StoredProcName
					,SearchString
					,UserID
					)
				VALUES (
					@StoredProcName
					,@SearchString
					,@UserID
					)

				SET @ID = IDENT_CURRENT('SearchQueryLog')
		 
		END
		COMMIT TRAN
		Select @ID AS SearchQueryLogId
	END TRY

	BEGIN CATCH
	   IF @@TRANCOUNT > 0 
		  BEGIN
			 ROLLBACK TRAN
		  END
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

