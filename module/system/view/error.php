<!-- Page d'erreur (Core\ErrorPage) -->
<main class="d-flex flex-justify-center flex-align-center flex-column" style="margin-top: 60px; min-height: calc(100vh - 150px); width: 100%;">
    <div class="card p-5 text-center" style="width: 480px; max-width: 90vw;">
        <div class="mb-3">
            <span class="<?php echo htmlspecialchars($data['errorIcon']); ?> mif-4x fg-red"></span>
        </div>
        <h2 class="mb-2"><?php echo htmlspecialchars($data['errorTitle']); ?></h2>
        <p class="text-muted mb-4">
            <?php echo (int)$data['errorCode']; ?>
        </p>

        <div class="remark alert text-left">
            <?php echo htmlspecialchars($data['errorText']); ?>
        </div>

        <div class="d-flex flex-justify-center flex-wrap mt-4" style="gap: 8px;">
            <button type="button" class="button" onclick="history.back();">
                <span class="mif-arrow-left mr-1"></span><?php echo htmlspecialchars($data['txt']['SYS_BTN_BACK'] ?? 'SYS_BTN_BACK'); ?>
            </button>
            <a href="<?php echo URLROOT; ?>/" class="button primary">
                <span class="mif-home mr-1"></span><?php echo htmlspecialchars($data['txt']['SYS_HOME'] ?? 'SYS_HOME'); ?>
            </a>
            <?php if (!\Core\Auth::isLoggedIn()): ?>
                <a href="<?php echo URLROOT; ?>/user/login" class="button">
                    <span class="mif-enter mr-1"></span><?php echo htmlspecialchars($data['txt']['SYS_LOGIN'] ?? 'SYS_LOGIN'); ?>
                </a>
            <?php endif; ?>
        </div>
    </div>
</main>
