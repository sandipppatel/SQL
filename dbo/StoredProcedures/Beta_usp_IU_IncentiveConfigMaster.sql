


CREATE PROCEDURE [Beta_usp_IU_IncentiveConfigMaster]
	-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 10-09-2019
	-- Description	: Insert or update IncentiveConfigMaster for individual 
	-- Parameters	: Exec [Beta_usp_IU_IncentiveConfigMaster]'
	-- =============================================
@IncentiveConfigID INT=0
,@RoleID INT
,@Years INT
,@Quarters INT
,@QuarterStartDate DATETIME
,@QuarterEndDate DATETIME
,@MarginMin NUMERIC(9,2)
,@MarginMax NUMERIC(9,2)=NULL
,@ProposedAmount NUMERIC(9,2)
,@IncentiveTypeID INT
,@ConditionID INT
,@CreatedOrModifiedBy INT=0
,@CompanyID TINYINT

AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT=0
		IF ( @IncentiveConfigID=0 AND NOT EXISTS (SELECT 1 FROM IncentiveConfigMaster WITH(NOLOCK)
				WHERE Quarters = @Quarters 
					AND Years=@Years 
					AND ConditionID=@ConditionID
					AND IncentiveTypeID=@IncentiveTypeID
					AND RoleID=@RoleID 
					AND CompanyID=@CompanyID
					AND ProposedAmount = @ProposedAmount))
			BEGIN
				INSERT INTO [dbo].IncentiveConfigMaster (RoleID,Years,Quarters,QuarterStartDate,QuarterEndDate,MarginMin,MarginMax,ProposedAmount,IncentiveTypeID,ConditionID,CompanyID,CreatedBy,CreatedDate,ModifiedBy,ModifiedDate)
				VALUES (@RoleID,@Years,@Quarters,@QuarterStartDate,@QuarterEndDate,@MarginMin,@MarginMax,@ProposedAmount,@IncentiveTypeID,@ConditionID,@CompanyID,@CreatedOrModifiedBy,GETDATE(),@CreatedOrModifiedBy,GETDATE())
				SET @ID = IDENT_CURRENT('IncentiveConfigMaster')
			END
		ELSE IF (@IncentiveConfigID>0)
			BEGIN
				UPDATE [dbo].IncentiveConfigMaster
				SET RoleID=@RoleID				
					,Years=@Years
					,Quarters=@Quarters
					,QuarterStartDate=@QuarterStartDate
					,QuarterEndDate=@QuarterEndDate
					,MarginMin=@MarginMin
					,MarginMax=@MarginMax
					,ProposedAmount=@ProposedAmount
					,IncentiveTypeID=@IncentiveTypeID
					,ConditionID=@ConditionID
					,ModifiedBy=@CreatedOrModifiedBy	
					,ModifiedDate=GETDATE()				
				WHERE IncentiveConfigID = @IncentiveConfigID

				SET @ID = @IncentiveConfigID			
		END
		SELECT @ID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

