

CREATE PROCEDURE [Beta_usp_IU_Feedback]
	-- =============================================
	-- Author: HARESH KYADA
	-- Create date	: 09/13/2017
	-- Description	: Insert or update Feedback for individual 
	/*Parameters	: Exec [Usp_IU_Feedback] 
*/
	-- =============================================
	 @FeedbackID INT = 0
	,@CreatedBy INT = 0
	,@Description VARCHAR(MAX) = ''
	,@FeedbackTypeID INT=0
	,@FeedbackStatusID INT=0
	,@SeverityTypeID INT=0
	,@Reason varchar(Max)=''
	,@Implicationofnoaction VARCHAR(MAX)=''
	,@CompanyID TINYINT=NULL
	
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT=0

		IF (
				@FeedbackID = 0
				)
		
			BEGIN
			
				INSERT INTO [dbo].Feedback (
					CreatedBy
					,CreateDate
					,Description
					,SeverityTypeID,
					FeedbackTypeID,
					Reason,
					Implicationofnoaction,
					FeedbackStatusID
					,CompanyID
					)
				VALUES (
					@CreatedBy
					,GETDATE()
					,RTRIM(LTRIM(isnull(@Description,'')))
				     ,@SeverityTypeID
					,@FeedbackTypeID
					,RTRIM(LTRIM(isnull(@Reason,'')))
					,RTRIM(LTRIM(isnull(@Implicationofnoaction,'')))
					,@FeedbackStatusID
					,@CompanyID
					)

				SET @ID = IDENT_CURRENT('Feedback')				
			END
			ELSE
					BEGIN
						UPDATE [dbo].Feedback
						SET CreatedBy = @CreatedBy
							,Description = RTRIM(LTRIM(isnull(@Description,'')))
							,Reason = RTRIM(LTRIM(isnull(@Reason,'')))
							,Implicationofnoaction=RTRIM(LTRIM(isnull(@Implicationofnoaction,'')))
							,SeverityTypeID=@SeverityTypeID
							,FeedbackTypeID=@FeedbackTypeID
							,FeedbackStatusID=@FeedbackStatusID
							,CompanyID=@CompanyID
						WHERE FeedbackID = @FeedbackID

						SET @ID = @FeedBackID
					END


			IF @ID <> 0 and @@TRANCOUNT = 0 
				BEGIN
					Insert into FeedbackCabStatusLog
								(FeedbackID
								,FeedbackStatusID
								,CreatedBy
								,CreatedDate)
					Values(@ID,@FeedbackStatusID,@CreatedBy,GetDate())
				END
			 
			 --------------  Added by sandip Patel on 21 Aug 2018 for Cab Entry export to Rangam intranet ---------------------
			 EXEC [dbo].[Usp_IU_Replica_Feedback] 
				 @FeedbackID = @ID
				 ,@CreatedBy = @CreatedBy
				 ,@Description = @Description
				 ,@FeedbackTypeID = @FeedbackTypeID
				 ,@FeedbackStatusID = @FeedbackStatusID
				 ,@SeverityTypeID = @SeverityTypeID
				 ,@Reason = @Reason
				 ,@Implicationofnoaction = @Implicationofnoaction;

		SELECT @ID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

