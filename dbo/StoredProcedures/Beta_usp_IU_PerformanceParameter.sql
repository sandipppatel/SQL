

CREATE PROCEDURE [Beta_usp_IU_PerformanceParameter]
-- =============================================
-- Author :HARESH KYADA 
-- Create date	: 09/13/2017
-- Description	: Insert or update PerformanceParameter for individual 
/*
	Parameters	: Exec [Usp_IU_PerformanceParameter] 
				    @PerformanceID  = 1
				   ,@SubmissionPerday  = 2
				   ,@InterviewPerMonth  = 5
				   ,@HiresPerMonth  = 2
				   ,@CallsPerDay  = 100
				   ,@ResourceWorked  = 75

*/
-- =============================================
	@PerformanceID INT = 0
	,@SubmissionPerday INT = 0
	,@InterviewPerMonth INT = 0
	,@HiresPerMonth INT = 0
	,@CallsPerDay INT = 0
	,@ResourceWorked INT = 0
	,@CompanyID TINYINT=NULL
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT

		IF (
				@SubmissionPerday <> 0
				AND @SubmissionPerday IS NOT NULL
				AND @InterviewPerMonth <> 0
				AND @InterviewPerMonth IS NOT NULL
				AND @HiresPerMonth <> 0
				AND @HiresPerMonth IS NOT NULL
				AND @CallsPerDay <> 0
				AND @CallsPerDay IS NOT NULL
				AND @ResourceWorked <> 0
				AND @ResourceWorked IS NOT NULL
				)
		BEGIN
			IF (
					NOT EXISTS (
						SELECT 1
						FROM PerformanceParameter WITH (NOLOCK)
						WHERE PerformanceID = @PerformanceID
						)
					)
			BEGIN
				--INSERT INTO [dbo].PerformanceParameter (
				--	SubmissionPerday
				--	,InterviewPerMonth
				--	,HiresPerMonth
				--	,CallsPerDay
				--	,ResourceWorked
				--,CompanyID 
				--	)
				--VALUES (
				--	@SubmissionPerday
				--	,@InterviewPerMonth
				--	,@HiresPerMonth
				--	,@CallsPerDay
				--	,@ResourceWorked
				--,@CompanyID 
				--	)

				SET @ID = IDENT_CURRENT('PerformanceParameter')
			END
			ELSE
			BEGIN
				UPDATE [dbo].PerformanceParameter
				SET SubmissionPerday = @SubmissionPerday
					,InterviewPerMonth = @InterviewPerMonth
					,HiresPerMonth = @HiresPerMonth
					,CallsPerDay = @CallsPerDay
					,ResourceWorked = @ResourceWorked
					,CompanyID=@CompanyID
				WHERE PerformanceID = @PerformanceID

				SET @ID = @PerformanceID
			END
		END

		SELECT @ID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

