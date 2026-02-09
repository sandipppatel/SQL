CREATE PROCEDURE [Usp_RTN_Get_EmailCodeAuthentication] 

/*
Author		 : Sandip Patel
Updated On	 : 26/02/2018
Description	 : Get Authentication data.
Parameters	 : exec [dbo].[Usp_RTN_Get_EmailCodeAuthentication] @CandidateID = 1250823, @EmailCode = 1250823
** Change History
**************************
** CR   Date        Author  Description (Why this change)
** --   --------   -------   ------------------------------------
** 1    27/03/2023   Kunal/Toseef      CAB - 9226
*/

--DECLARE
@CandidateID INT = 0,
@EmailCode   INT = 0
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
                IF EXISTS (
                 SELECT 1
                 FROM CandidateAppVerification CM WITH (NOLOCK)
                 WHERE CM.CandidateID = @CandidateID
                       AND EmailCode = @EmailCode
                ) 
                    BEGIN
                        IF EXISTS
                        (
                            SELECT 1
                            FROM CandidateAppVerification CM WITH (NOLOCK)
                            WHERE CM.CandidateID = @CandidateID
                                AND EmailCode = @EmailCode                                 
								AND EntryDate >= GETDATE()
                        )			  
                        BEGIN
                            UPDATE CandidateAppVerification
                            SET
                                IsVerify = 1,
                                VerificationDate = GETDATE()
                            WHERE CandidateID = @CandidateID
                                AND EmailCode = @EmailCode;

                            SELECT *
                            FROM dbo.UDF_GetSPStatusAndMessage(1, 48);
                            RETURN;
                        END;
                        ELSE
                            BEGIN
                               -- SELECT 0 AS Status, 'The Security code you entered does not match the code we sent, or it has expired.' as Message;
								SELECT *
								FROM dbo.UDF_GetSPStatusAndMessage(0, 75);
                                RETURN;
                            END
                    END
                ELSE
                    BEGIN
                     SELECT *
                        FROM dbo.UDF_GetSPStatusAndMessage(0, 49);
                     RETURN;
                    END
             SET NOCOUNT OFF;
         END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;
         END CATCH;
     END;

GO

