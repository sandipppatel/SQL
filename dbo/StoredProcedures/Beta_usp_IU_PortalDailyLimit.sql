CREATE PROCEDURE [Beta_usp_IU_PortalDailyLimit]
-- =============================================
-- Author :HARESH KYADA 
-- Create date	: 09/13/2017

-- Description	: Insert or update PortalDailyLimit for individual 
/*
	Parameters	: Exec [Usp_IU_PortalDailyLimit] 0
*/
-- =============================================
	@PortalID INT = 0
	,@CompanyID TINYINT=NULL
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT=0
		DECLARE @DailyLimitID INT=0
		DECLARE @DailyView INT = 1
		DECLARE @DailyLimit INT=150

		DECLARE @PortalName VARCHAR(50)
		
			IF(@PortalID=1)--MONSTER LIMIT
				BEGIN
					SELECT @DailyLimit = KeyValue  from AppConfig WITH(NOLOCK) where KeyText='Monster.PortalLimit' and CompanyID = @CompanyID
				END
			ELSE IF(@PortalID=2)--CAREER BUILDER LIMIT
				BEGIN
				    SELECT @DailyLimit = KeyValue  from AppConfig WITH(NOLOCK) where KeyText='CareerBuilder.PortalLimit' and CompanyID = @CompanyID
				END 
			ELSE IF(@PortalID=3) -- DICE LIMIT
				BEGIN
					SET @DailyLimit=150
				END

		Declare @RemainingView int=0
		Declare @Limit int=0
		Declare @DailyViewCount int =0

		SELECT  @DailyViewCount= count(0) from CandidatePortal cp WITH (NOLOCK)
					INNER JOIN  CandidateMaster cm WITH (NOLOCK) 
						ON cm.CandidateID=cp.CandidateID
				WHERE DATEADD(dd, 0, DATEDIFF(dd, 0, CP.CreatedDate))=DATEADD(dd, 0, DATEDIFF(dd, 0, GETDATE()))
					AND CP.PortalNameID=@PortalID AND CM.CompanyID=@CompanyID
					AND PortalResumeID is not null and PortalResumeID <> '' -- Added by Nehal/Haresh

		IF EXISTS (SELECT 1
						FROM PortalDailyLimit WITH (NOLOCK)
						WHERE PortalID = @PortalID
						 AND DATEDIFF(DAY,DailyViewDate,GETDATE())=0)
			BEGIN

				SELECT @RemainingView=@DailyLimit-@DailyViewCount
						FROM PortalDailyLimit WITH (NOLOCK)
						WHERE PortalID = @PortalID AND CompanyID=@CompanyID
						 AND DATEDIFF(DAY,DailyViewDate,GETDATE())=0
				IF @RemainingView<=0
					Begin
						SET @ID=-1
					End
			END

		IF @ID<>-1
			BEGIN
				IF (@PortalID <> 0 AND @PortalID IS NOT NULL)
				BEGIN
					IF (NOT EXISTS (SELECT 1
								FROM PortalDailyLimit WITH (NOLOCK)
								WHERE PortalID = @PortalID AND CompanyID=@CompanyID
								 AND DATEDIFF(DAY,DailyViewDate,GETDATE())=0))
					BEGIN
						INSERT INTO [dbo].PortalDailyLimit (
							DailyLimit
							,DailyView
							,DailyViewDate
							,PortalID
							,CompanyID 
							)
						VALUES (
							@DailyLimit
							,@DailyViewCount
							,GETDATE()
							,@PortalID
							,@CompanyID 
							)

						SET @ID = IDENT_CURRENT('PortalDailyLimit')
					END
					ELSE
					BEGIN
						SELECT @DailyView=DailyView,@DailyLimitID=DailyLimitID
								FROM PortalDailyLimit WITH (NOLOCK)
								WHERE PortalID = @PortalID AND CompanyID=@CompanyID
								 AND DATEDIFF(DAY,DailyViewDate,GETDATE())=0
						--SET @DailyView=@DailyView + 1

						UPDATE [dbo].PortalDailyLimit
							SET DailyView = @DailyViewCount
								,CompanyID=@CompanyID
						WHERE DailyLimitID = @DailyLimitID

						SET @ID = @DailyLimitID
					END
				END
			END
		SELECT @ID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

