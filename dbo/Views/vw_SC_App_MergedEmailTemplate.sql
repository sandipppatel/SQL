-- =============================================
-- Author        : Toseef Khilji
-- Create date   : 25 Oct 2023
-- Description   : Get Merged Email Template Body + Master
-- =============================================
-- Modify your view to include TenantTemplateTxnId
CREATE VIEW [dbo].[vw_SC_App_MergedEmailTemplate]


AS
WITH EmailBodyCTE AS (
    SELECT
        TT.TenantTemplateTxnId, -- Include TenantTemplateTxnId
        TT.Subject,
        CASE
            WHEN TT.TenantTemplateLayoutTxnId IS NOT NULL 
            THEN 
            REPLACE(
                                TTL.Layout,
                                '#RENDER-BODY#',
                                TT.Body
                            )
            ELSE TT.Body
        END AS EmailBody,TT.Title
    FROM
        TenantTemplateTxn TT WITH(NOLOCK)
    LEFT JOIN
        TenantTemplateLayoutTxn TTL WITH(NOLOCK) ON TT.TenantTemplateLayoutTxnId = TTL.TenantTemplateLayoutTxnId
)

SELECT
    E.TenantTemplateTxnId,
    E.Subject,
    REPLACE(
        REPLACE(
            REPLACE(
                REPLACE(
                    E.EmailBody,
                    '#link-contact#',
                    (SELECT hashtagurl FROM EmailTemplateUrl WITH(NOLOCK) WHERE hashtag = '#link-contact#')
                ),
                '#link-terms#',
                (SELECT hashtagurl FROM EmailTemplateUrl WITH(NOLOCK) WHERE hashtag = '#link-terms#')
            ),
            '#link-privacy-policy#',
            (SELECT hashtagurl FROM EmailTemplateUrl WITH(NOLOCK) WHERE hashtag = '#link-privacy-policy#')
        ),
        '#link-mail-image#',
        (SELECT hashtagurl FROM EmailTemplateUrl WITH(NOLOCK) WHERE hashtag = '#link-mail-image#')
    ) AS EmailBody,E.Title
FROM EmailBodyCTE E;

GO

