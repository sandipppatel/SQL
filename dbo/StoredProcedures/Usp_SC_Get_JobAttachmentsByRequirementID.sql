
CREATE PROCEDURE [Usp_SC_Get_JobAttachmentsByRequirementID]
-- =============================================
-- Author:		Vaibhavi Raval
-- Create date:	26th Feb 2019
-- Description:	Get Requirement Attachments by RequirementID
-- Modified:    
--      10-Dec-2020 - Brett Wertz - Added IsClientUser input to 
--          restrict the types of attachments that are returned for Client Users.
-- Parameters:      Exec [dbo].[Usp_Get_JobAttachmentsByRequirementID] 1
-- =============================================
-- Add the parameters for the stored procedure here
@RequirementID           INT = 0,
@RequirementAttachmentID INT = 0,
@IsClientUser            BIT = 0, 
@ClientID                INT = 0
AS
    BEGIN
        -- SET NOCOUNT ON added to prevent extra result sets from
        SET NOCOUNT ON;
        BEGIN TRY

            /*Get Profile Image URL*/

            DECLARE @ProfileSiteURL VARCHAR(200)= NULL;
            SELECT @ProfileSiteURL = URLName
            FROM WebsiteURL WITH (NOLOCK)
            WHERE URLID = 1;
		   
            IF EXISTS
            (
                SELECT 1
                FROM RequirementAttachment RA WITH (NOLOCK)
                WHERE RequirementID = @RequirementID
            )
                BEGIN
                    SELECT COUNT(0) OVER() AS TotalCount,
                        RA.RequirementAttachmentID,
                        RA.MediaName,
                        RA.MediaType,
                        RA.FileExtension,
                        RA.MediaContent,
                        RA.RequirementID,
                        RA.CreatedDate,
                        RA.CreatedBy
                    FROM RequirementAttachment RA WITH (NOLOCK) 
                    WHERE RA.RequirementID = @RequirementID
                        AND RA.IsActive = 1
                        AND 
                        (
                            (@RequirementAttachmentID > 0 AND RA.RequirementAttachmentID = @RequirementAttachmentID)
                            OR (@RequirementAttachmentID = 0 AND 1 = 1)
                        )
                        AND 
                        (
                            @IsClientUser = 0
                            OR
                            (
                                -- Can only retrieve the list of attachments by same Client
                                RA.CreatedBy > 0 
                                AND @IsClientUser = 1
                                AND EXISTS
                                (
                                    SELECT 1 
                                    FROM RequirementAttachment RA WITH (NOLOCK)
                                    INNER JOIN RequirementMaster RM WITH (NOLOCK) ON RA.RequirementID = RM.RequirementID
                                    LEFT JOIN ClientUserTxn CUT WITH (NOLOCK) ON RA.CreatedBy = CUT.UserID
                                    WHERE CUT.ClientID = @ClientID 
                                        AND RA.RequirementID = @RequirementID
                                        AND RM.ClientID = @ClientID
                                )
                            )
                        )
                    ORDER BY RA.RequirementAttachmentID DESC                     
                    OPTION(RECOMPILE);
                END;
            ELSE
                BEGIN
                    SELECT *
                    FROM UDF_SC_GetSPStatusAndMessage(0, 244);
                END;
        END TRY
        BEGIN CATCH
            EXEC dbo.Usperrorhandling;
            SELECT *
            FROM UDF_SC_GetSPStatusAndMessage(0, 207);
        END CATCH;
    END;

GO

