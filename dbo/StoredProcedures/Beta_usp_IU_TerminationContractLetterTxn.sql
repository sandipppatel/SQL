
CREATE PROCEDURE [dbo].[Beta_usp_IU_TerminationContractLetterTxn]
	-- =============================================
	-- Author		: HARESH KYADA
	-- Create date	: 07/30/2020
	-- =============================================
@TerminatonID INT=0
,@ContractName VARCHAR(50)=NULL
,@LetterText VARCHAR(MAX)=NULL
,@SelectionID INT=0
,@EmploymentProjectStatusMasterID INT=0
,@EmailToCandidateID INT=0
,@CompanyID TINYINT=NULL
,@CreatedOrModifiedBy INT=0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT	
		
		IF(@EmailToCandidateID=0)
			BEGIN	
				IF NOT EXISTS (SELECT 1
						FROM TerminationContractLetterTxn WITH (NOLOCK)
						WHERE SelectionID = @SelectionID AND CompanyID=@CompanyID
					)
					BEGIN
						INSERT INTO [dbo].TerminationContractLetterTxn (ContractName,LetterText,SelectionID,EmploymentProjectStatusMasterID,CompanyID,CreatedBy,CreatedDate)
						VALUES (@ContractName,@LetterText,@SelectionID,@EmploymentProjectStatusMasterID,@CompanyID,@CreatedOrModifiedBy,GETDATE())

						SET @ID = IDENT_CURRENT('TerminationContractLetterTxn')
					END
				ELSE
					BEGIN
						UPDATE [dbo].TerminationContractLetterTxn
							SET ContractName=@ContractName
							,LetterText=@LetterText
							,SelectionID=@SelectionID
							,ModifiedBy=@CreatedOrModifiedBy
							,ModifiedDate=GETDATE()
							,EmploymentProjectStatusMasterID=@EmploymentProjectStatusMasterID
						
						WHERE SelectionID = @SelectionID AND CompanyID=@CompanyID
					END	
			END
		ELSE
			BEGIN
				UPDATE [dbo].TerminationContractLetterTxn
					SET EmailToCandidateID=@EmailToCandidateID
				WHERE SelectionID = @SelectionID AND CompanyID=@CompanyID 
			END
		SELECT @SelectionID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

