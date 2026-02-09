

CREATE PROCEDURE [Beta_usp_IU_FeedbackByAnotherUser]
	-- =============================================
	-- Author: HARESH KYADA
	-- Create date	: 09/13/2017
	-- Description	: Insert or update FeedbackByAnotherUser for individual 
	/*Parameters	: Exec [Usp_IU_FeedbackByAnotherUser] 
*/
	-- =============================================
	 @FeedbackID int=0
      ,@CreatedBy int=0
      ,@YourComment varchar(Max)=''
	 ,@FeedbackStatusID INT = 0
	 ,@CompanyID TINYINT=NULL
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT

		if (@YourComment is not null and @YourComment <> '')
			BEGIN
			
				Insert into FeedbackByAnotherUser
				(
				    FeedbackID,
				    CreatedBy,
				    YourComment,
				    CreatedDate
					,CompanyID
				)
				values(
				    @FeedbackID,
				    @CreatedBy,
				    isnull(@YourComment,''),
				    getdate()
					,@CompanyID
				)
				--Update feedback status for managers and dev team
				IF @FeedbackStatusID <> 0
				BEGIN
				    UPDATE Feedback
				    SET FeedbackStatusID = @FeedbackStatusID 
					,CompanyID=@CompanyID
				    WHERE FeedbackID = @FeedbackID
				END

				SET @ID = IDENT_CURRENT('FeedbackByAnotherUser')
				select @ID
			END
		
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

