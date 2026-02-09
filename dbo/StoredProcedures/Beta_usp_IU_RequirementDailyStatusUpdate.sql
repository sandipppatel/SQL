CREATE PROCEDURE [Beta_usp_IU_RequirementDailyStatusUpdate]		        	


-- =============================================
-- Author :Shailesh Desai
-- Create date	: MAY/06/2020
-- Description	: Insert/Update Requirement Daily Status Update
-- Parameters	: Exec [Beta_usp_IU_RequirementDailyStatusUpdate]

--Updated By : Sweta Rana
--Updated On : 06-23-2021
--Added 2 New fields AMRemarks ,SDM Remarks
--Table Effected : RequirementDailyStatusUpdate
-- =============================================
		
		@RequirementID	int=0
		,@TLRemarks varchar(500) = null
		,@QueFirst varchar(500) = null
		,@QueSec varchar(500) = null
		,@QueThird varchar(500) = null
		,@CreatedOrModifiedBy	int=0
		,@CompanyID TINYINT=NULL
		,@AMRemarks varchar(500) = null
		,@SDMRemarks varchar(500) = null
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;				
 				BEGIN
					
					INSERT INTO RequirementDailyStatusUpdate(
								RequirementID
								,TLRemarks
								,QueFirst
								,QueSec
								,QueThird
								,CreatedBy
								,CreateDate
								,CompanyID
								,AMRemarks
								,SDMRemarks)
					Values(@RequirementID
								,@TLRemarks
								,@QueFirst
								,@QueSec
								,@QueThird
								,@CreatedOrModifiedBy
								,GETDATE()
								,@CompanyID
								,@AMRemarks
								,@SDMRemarks
								)

				END		
		SET NOCOUNT OFF;		
	END TRY       
	BEGIN CATCH
		EXEC dbo.uspErrorHandling 
	END CATCH;
END

GO

