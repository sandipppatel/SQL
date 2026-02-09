
CREATE PROCEDURE [Usp_IU_RequirementMarketingAndClientUpdate]
-- =============================================
--	Author:	Haresh Kyada
--	Create date: 30/04/2018
--	Description: update and insert marketing details and client update
--	Parameters	:	Exec [Usp_IU_RequirementMarketingAndClientUpdate] 
--	
-- =============================================
-- Add the parameters for the stored procedure here		
	@RequirementID INT =0
	,@RequirementMarketingNoteText	VARCHAR(max) = null	 
	,@RequirementUpdateClientText	VARCHAR(max) =null
	,@OverWriteKeywords VARCHAR(MAX)=NULL 
	,@CreatedOrModifiedBy INT=0
	,@ViewID INT  = NULL 
AS
BEGIN
	BEGIN TRY
	-- SET NOCOUNT ON added to prevent extra result sets from
	
	SET NOCOUNT ON;
	--Add/Update RequirementMaster
	IF (@RequirementID is not null and @RequirementID <> 0 )
		BEGIN	
			--overwrite keywords log
			IF(@OverWriteKeywords IS NOT NULL OR @OverWriteKeywords<>'')
				BEGIN
					INSERT INTO RequirementJobDescOverWriteKeywords(RequirementID,OverWriteKeyword,UserID,AllowedDate,TextType)
					VALUES(@RequirementID,@OverWriteKeywords,@CreatedOrModifiedBy,GETDATE(),2)
				END
			--end of log
			
			--Requirement business  Development Manager
			EXEC Usp_IU_RequirementMarketingNote @RequirementMarketingNoteText, @RequirementID, @ViewID
			
			--add/update RequirementUpdateClient
			EXEC Usp_IU_RequirementUpdateClient @RequirementUpdateClientText, @RequirementID
		SELECT @RequirementID
		END						
	END TRY       
	BEGIN CATCH
		EXEC dbo.uspErrorHandling 
	END CATCH;
END

GO

