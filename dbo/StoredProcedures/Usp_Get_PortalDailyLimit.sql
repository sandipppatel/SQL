CREATE PROCEDURE [Usp_Get_PortalDailyLimit]
	-- =============================================
	-- Author: HARESH KYADA
	-- Create date	: 22-Jan-16
	-- Description	:  PortalDailyLimit for individual 
	/*Parameters	: Exec [Usp_Get_PortalDailyLimit] 
*/
	-- =============================================
	@PortalID INT = 0,
	@RoleID INT=0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;
		

		DECLARE @DailyLimit INT=150
			IF(@PortalID=1)--MONSTER LIMIT
				BEGIN
					SET @DailyLimit=450				
				END
			ELSE IF(@PortalID=2)--CAREER BUILDER LIMIT
				BEGIN
					--SA Role Only career builder view (daily limit 50)
					IF @RoleID=10
						BEGIN
							SET @DailyLimit=100
						END
					ELSE
						BEGIN
							SET @DailyLimit=450
						END
				END 
			ELSE IF(@PortalID=3) -- DICE LIMIT
				BEGIN
					SET @DailyLimit=150
				END

		


		Declare @DailyViewCount int
 
		SELECT  @DailyViewCount= count(0) from CandidatePortal cp WITH (NOLOCK)
			INNER JOIN  CandidateMaster cm WITH (NOLOCK) 
				ON cm.CandidateID=cp.CandidateID
		WHERE DATEADD(dd, 0, DATEDIFF(dd, 0, CP.CreatedDate))=DATEADD(dd, 0, DATEDIFF(dd, 0, GETDATE()))
			AND CP.PortalNameID=@PortalID
			AND PortalResumeID is not null and PortalResumeID <> '' -- Added by Nehal/Haresh

       
		IF(EXISTS(SELECT  1 FROM PortalDailyLimit WITH (NOLOCK)
			WHERE PortalID = @PortalID
				AND DATEDIFF(DAY,DailyViewDate,GETDATE())=0))
			BEGIN
				SELECT  DailyLimit=@DailyLimit
					,@DailyViewCount AS DailyView
					,PortalID 
					,LimitExceed=CASE WHEN (@DailyLimit-@DailyViewCount)<=0 THEN 1 ELSE 0 END
				FROM PortalDailyLimit WITH (NOLOCK)
					WHERE PortalID = @PortalID
						AND DATEDIFF(DAY,DailyViewDate,GETDATE())=0						
			END
		ELSE
			BEGIN
				SELECT  DailyLimit=@DailyLimit  
				,@DailyViewCount AS DailyView
				,PortalID =@PortalID				
				,LimitExceed=0
			END
		
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

