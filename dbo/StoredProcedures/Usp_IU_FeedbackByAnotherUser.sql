


CREATE PROCEDURE [Usp_IU_FeedbackByAnotherUser]
	-- =============================================
	-- Author: Riyaz
	-- Create date	: 5-17-2016
	-- Description	: Insert or update FeedbackByAnotherUser for individual 
	/*Parameters	: Exec [Usp_IU_FeedbackByAnotherUser] 
*/
	-- =============================================
	 @FeedbackID int=0
      ,@CreatedBy int=0
      ,@YourComment varchar(Max)=''
	 ,@FeedbackStatusID INT = 0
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
				 
				)
				values(
				    @FeedbackID,
				    @CreatedBy,
				    isnull(@YourComment,''),
				    getdate()
				)
				--Update feedback status for managers and dev team
				IF @FeedbackStatusID <> 0
				BEGIN
				    UPDATE Feedback
				    SET FeedbackStatusID = @FeedbackStatusID 
				    WHERE FeedbackID = @FeedbackID
				END

				SET @ID = IDENT_CURRENT('FeedbackByAnotherUser')
				select @ID

				IF @FeedbackID <> 0
				BEGIN
					Insert into FeedbackCabStatusLog
								(FeedbackID
								,FeedbackStatusID
								,CreatedBy
								,CreatedDate)
					Values(@FeedbackID,@FeedbackStatusID,@CreatedBy,GetDate())
				END
			END
		
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

