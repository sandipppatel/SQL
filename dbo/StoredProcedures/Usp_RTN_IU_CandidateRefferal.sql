
CREATE PROCEDURE [Usp_RTN_IU_CandidateRefferal]

    /*
Author		: Sudhir Chovatia
Created On	: 29 April 2021
Description	: Insert/Update refferal entry
Parameters	: EXEC [dbo].[Usp_RTN_IU_CandidateRefferal]
*/

    @CandidateID            INT            = 0,
    @ReferByCandidateID		INT             = 0,
    @RequirementID			INT             = 0,
    @CompanyID				INT				= 1	,
    @ReferredName			VARCHAR(100)	= NULL,
    @ReferredEmail			VARCHAR(100)	= NULL,
    @ReferredPhone			VARCHAR(100)	= NULL,
    @BankAccountName		VARCHAR(250)	= NULL,
    @BankAccountNumber		VARCHAR(250)	= NULL,
    @IFSCCode				VARCHAR(250)	= NULL

AS
BEGIN
    BEGIN TRY
            SET NOCOUNT ON;
             --BEGIN TRANSACTION;
             DECLARE @ID INT;
             IF @CandidateID > 0
			 BEGIN

        INSERT INTO [dbo].CandidateReferralTxn
            (CandidateID
            ,ReferralByCandidateID
            ,RequirementID
            ,CompanyID
            )
        VALUES
            (@CandidateID
                      , @ReferByCandidateID
					  , @RequirementID                   
					  , @CompanyID
                     );


        IF (@ReferredName IS NOT NULL OR @ReferredEmail  IS NOT NULL OR @ReferredPhone  IS NOT NULL)
            BEGIN
            INSERT INTO [dbo].[CandidateReferral]
                ([CandidateID]
                ,[ReferredName]
                ,[ReferredEmail]
                ,[ReferredPhone]
                ,[ReferredRelationship]
                ,[ClientID]
                ,[IsRCIEmployee]
                ,CompanyID
                ,BankAccountName
                ,BankAccountNumber
                ,IFSCCode
                )
            VALUES
                (@CandidateID
						, @ReferredName
						, @ReferredEmail
						, REPLACE(@ReferredPhone,'-','')
						, NULL
						, NULL
						, 0
						, @CompanyID
						, @BankAccountName
						, @BankAccountNumber
						, @IFSCCode
						)
        END

        SELECT 1 AS Status, 'Thank you very much for referring' AS Message
    END;      
		SET NOCOUNT OFF;
        END TRY
        BEGIN CATCH
		    EXEC dbo.uspErrorHandling
		    SELECT 0 AS Status, 'Something went wrong. Please try again later' AS Message
        END CATCH;
END;

GO

