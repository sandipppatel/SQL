

CREATE PROCEDURE [Beta_usp_IU_RequirementUserTxn]
-- =============================================
-- Author :HARESH KYADA 
-- Create date	: 09/13/2017

-- Description	: Insert/update RequirementUserTxn
-- Parameters	: Exec [Usp_IU_RequirementUserTxn]  0,null,null,null,null,0,0

--Modified By Sweta Rana-22-12-2020
-- Added DSD ID (Director Service Delivery)
------------------------------------------------------------------------------------------------------
--SrNo.                        UpdatedDate                    UpdatedBy                     Description
--1                            09-Feb-2024					  Shailesh Desai                Added RecruitingManager and RecruitingLead In Requirement Level CAB ID 9201
--2                            08-March-2024				  Shailesh Desai                Added DirectorFulfillmentID In Requirement Level CAB ID 10275
------------------------------------------------------------------------------------------------------
-- =============================================
 @RequirementID int = 0 
,@RequirementManager int = null
,@TeamLead int =null
,@ResourceCoordinator int  =null
,@AccountManager int =null
,@IsTLApproved bit =0
,@IsRCApproved bit =0
,@CompanyID TINYINT=NULL
,@SDMID int =null
,@DSDID int=0
,@CreatedOrModifiedBy INT=0
,@RecruitingManager INT = 0
,@RecruitingLead INT = 0
,@DirectorFulfillmentID INT = 0

AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;

	DECLARE @OldSDMID INT = 0;

		IF NOT EXISTS (SELECT 1 FROM RequirementUserTxn  WITH (NOLOCK) WHERE RequirementID = @RequirementID)
 		BEGIN
			INSERT INTO  RequirementUserTxn 
				   ( RequirementManager, TeamLead, ResourceCoordinator, AccountManager, IsTLApproved, IsRCApproved, RequirementID ,CompanyID,SDMID,DSDID,CreatedBy,CreatedDate,RecruitingManager,RecruitingLead,DirectorFulfillmentID )
				VALUES
				   (@RequirementManager, @TeamLead, @ResourceCoordinator, @AccountManager, @IsTLApproved, @IsRCApproved, @RequirementID,@CompanyID,@SDMID,@DSDID,@CreatedOrModifiedBy,GETDATE() ,@RecruitingManager,@RecruitingLead,@DirectorFulfillmentID)

				INSERT INTO RequirementSDMLogTXN(RequirementID,OldSDMID,NewSDMID,CreatedBy,CreatedDate)
				VALUES(@RequirementID,@OldSDMID,@SDMID,@CreatedOrModifiedBy,GETDATE())
		END
		ELSE
		BEGIN
				SELECT @OldSDMID = ISNULL(SDMID,0) FROM RequirementUserTxn WHERE RequirementID = @RequirementID

				IF @OldSDMID != ISNULL(@SDMID,0)
				BEGIN
					INSERT INTO RequirementSDMLogTXN(RequirementID,OldSDMID,NewSDMID,CreatedBy,CreatedDate)
					VALUES(@RequirementID,@OldSDMID,@SDMID,@CreatedOrModifiedBy,GETDATE())
				END
			

			UPDATE RequirementUserTxn  SET RequirementManager = @RequirementManager, TeamLead = @TeamLead, 
					ResourceCoordinator = @ResourceCoordinator, AccountManager = @AccountManager, 
						IsTLApproved = @IsTLApproved, IsRCApproved = @IsRCApproved
						,CompanyID=@CompanyID
						,SDMID = @SDMID
						,DSDID=@DSDID
						,ModifiedBy = @CreatedOrModifiedBy
						,ModifiedDate = GETDATE()
						,RecruitingManager = @RecruitingManager
						,RecruitingLead = @RecruitingLead
						,DirectorFulfillmentID = @DirectorFulfillmentID
				    WHERE RequirementID = @RequirementID  
		END
	 
	     
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
	END CATCH;
END

GO

