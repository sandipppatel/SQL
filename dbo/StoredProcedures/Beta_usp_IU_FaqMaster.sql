


CREATE PROCEDURE [Beta_usp_IU_FaqMaster]
	-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 16-03-2020
	-- Description	: Insert or update Faq Master for individual 
	-- Parameters	: Exec [Beta_usp_IU_FaqMaster] 0,N'question 1','answer 1',1
	-- =============================================
@FaqID INT=0
,@FaqQuestion VARCHAR(500)=null
,@FaqAnswer VARCHAR(MAX)=null
,@CompanyID TINYINT=NULL
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT

			IF (@FaqID=0)
				BEGIN
					INSERT INTO [dbo].FaqMaster(
						FaqQuestion
						,FaqAnswer
						,CompanyID)
					VALUES (@FaqQuestion,@FaqAnswer,@CompanyID)
					
					SET @ID = IDENT_CURRENT('FaqMaster')
				END
			ELSE
				BEGIN
					UPDATE [dbo].FaqMaster
					SET FaqQuestion = @FaqQuestion
					,FaqAnswer = @FaqAnswer					
					WHERE FaqID = @FaqID
				SET @ID = @FaqID
			END
		SELECT @ID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

