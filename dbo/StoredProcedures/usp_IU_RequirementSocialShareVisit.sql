


CREATE PROCEDURE [usp_IU_RequirementSocialShareVisit]
--================================================
--	Author		: Haresh Kyada 
--	Created On	: 08/3/2017
--	Description	: [Usp_IU_RequirementSocialShareVisit]
--	Parameters	: EXEC Usp_IU_RequirementSocialShareVisit 			
--================================================
	@RequirementID int= 0
	,@ShareWith varchar(20) = NULL
	,@TypeOfCampaign varchar(20) = NULL
	,@ShareDate datetime = NULL 
AS
BEGIN
	BEGIN TRY
		---SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
		SET NOCOUNT ON
		DECLARE @ID INT
		
		IF (@RequirementID  IS NOT NULL and @RequirementID <> '')
				BEGIN
					INSERT INTO [dbo].[RequirementSocialShareVisit]
						([RequirementID]
						,[ShareWith]
						,[TypeOfCampaign]
						,[ShareDate]
						,[VisitDate])
					VALUES
						(@RequirementID
						,@ShareWith
						,@TypeOfCampaign
						,@ShareDate
						,GETDATE())
				END			
		SET NOCOUNT OFF
	END TRY
	BEGIN CATCH
		EXEC uspErrorHandling
		SELECT 0;
	END CATCH;
END

GO

