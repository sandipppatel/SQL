

CREATE PROCEDURE [Beta_usp_IU_CabApproveTxn]
	-- =============================================
	-- Author: Nehal
	-- Create date	: 07/29/2016
	-- Description	: Insert or update CabApproveTxn
	/*Parameters	: Exec [Usp_IU_CabApproveTxn] 
*/

	-- =============================================
	@CabApproveTxnID INT = 0
	,@UserID INT = 0
	,@RiskAnalysisID INT = 0
	,@IsApproved bit = 0
	,@IsDisApprove bit = 0
	,@IsTBD bit = 0
	,@IsNotPresent bit = 0
	,@CompanyID TINYINT=NULL
	AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;


		--if EXISTS(select 1 from CabApproveTxn WHERE RiskAnalysisID = @RiskAnalysisID AND UserID = @US
		IF(@CabApproveTxnID=0)
			BEGIN		
				INSERT INTO CabApproveTxn
							(
							UserID,
							RiskAnalysisID,
							IsApproved, 
							[IsDisApprove],
							[IsTBD],
							[IsNotPresent]
							,CompanyID
							)
						VALUES
							(
							@UserID
							,@RiskAnalysisID
							,@IsApproved
							,@IsDisApprove
							,@IsTBD
							,@IsNotPresent
							,@CompanyID
							)
						SET @CabApproveTxnID = IDENT_CURRENT('CabApproveTxn')
					SELECT @CabApproveTxnID
			END
		ELSE
			BEGIN	
					UPDATE CabApproveTxn
						SET UserID = @UserID
							,RiskAnalysisID = @RiskAnalysisID
							,IsApproved = @IsApproved
							,[IsDisApprove] = @IsDisApprove
							,[IsTBD] = @IsTBD
							,[IsNotPresent] = @IsNotPresent
							,CompanyID=@CompanyID
						WHERE CabApproveTxnID = @CabApproveTxnID
							
			END
			SELECT @CabApproveTxnID
					
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

